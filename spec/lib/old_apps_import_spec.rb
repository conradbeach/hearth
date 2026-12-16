require "rails_helper"

RSpec.describe OldAppsImport do
  let(:dir) { Pathname(Dir.mktmpdir) }
  let(:reminders_digest) { BCrypt::Password.create("reminders password") }
  let(:food_storage_digest) { BCrypt::Password.create("food storage password") }
  let(:time) { "'2026-10-20 18:00:00'" }

  after { FileUtils.rm_rf(dir) }

  # An old app's database, with the schema it had when it moved into Hearth.
  def old_database(name, sql)
    path = dir.join("#{name}.sqlite3")
    database = SQLite3::Database.new(path.to_s)
    database.execute_batch(file_fixture("old_apps/#{name}_schema.sql").read)
    database.execute_batch(sql)
    database.close
    path
  end

  def import(reminders_sql: "", food_storage_sql: "")
    described_class.new(reminders: old_database("reminders", reminders_sql),
      food_storage: old_database("food_storage", food_storage_sql)).run
  end

  it "copies Reminders' users, settings and API tokens included, under their ids" do
    import(reminders_sql: <<~SQL.squish)
      INSERT INTO users (id, email_address, password_digest, note_folders, ignored_folders, overdue_after_hours,
        reminders_note, api_token, reminder_filter, created_at, updated_at)
      VALUES (7, 'tabitha@example.com', '#{reminders_digest}', '["Tabitha"]', '["Tabitha/Clippings"]', 12,
        'Tabitha/Inbox.md', 'token-7', 'today', #{time}, #{time});
    SQL

    user = User.sole
    expect(user).to have_attributes(id: 7, email_address: "tabitha@example.com", note_folders: ["Tabitha"],
      ignored_folders: ["Tabitha/Clippings"], overdue_after_hours: 12, reminders_note: "Tabitha/Inbox.md",
      api_token: "token-7", reminder_filter: "today")
    expect(user.authenticate("reminders password")).to eq(user)
  end

  it "copies Reminders' reminders, completions, and notifications under their ids" do
    import(reminders_sql: <<~SQL.squish)
      INSERT INTO users (id, email_address, password_digest, created_at, updated_at)
      VALUES (1, 'tabitha@example.com', '#{reminders_digest}', #{time}, #{time});
      INSERT INTO reminders (id, note_path, line, directive, remind_at, created_at, updated_at)
      VALUES (3, 'Tabitha/Errands.md', '- [ ] Call the dentist (@friday 9am)', 'friday 9am', '2026-10-23 15:00:00',
        #{time}, #{time});
      INSERT INTO reminder_completions (id, user_id, reminder_id, text, note_path, created_at, updated_at)
      VALUES (4, 1, 3, 'Call the dentist', 'Tabitha/Errands.md', #{time}, #{time});
      INSERT INTO push_subscriptions (id, user_id, endpoint, p256dh_key, auth_key, created_at, updated_at)
      VALUES (5, 1, 'https://web.push.apple.com/tabitha', 'p256dh', 'auth', #{time}, #{time});
      INSERT INTO push_deliveries (id, push_subscription_id, reminder_id, title, receipt_token, created_at, updated_at)
      VALUES (6, 5, 3, 'Call the dentist', 'receipt-6', #{time}, #{time});
    SQL

    expect(Reminder.sole).to have_attributes(id: 3, directive: "friday 9am",
      remind_at: Time.utc(2026, 10, 23, 15))
    expect(Reminder::Completion.sole).to have_attributes(id: 4, user_id: 1, reminder_id: 3)
    expect(PushSubscription.sole).to have_attributes(id: 5, user_id: 1, app: "reminders")
    expect(PushDelivery.sole).to have_attributes(id: 6, push_subscription_id: 5, reminder_id: 3)
  end

  it "gives a person in both apps one user, keeping their Reminders password" do
    import(
      reminders_sql: <<~SQL.squish,
        INSERT INTO users (id, email_address, password_digest, created_at, updated_at)
        VALUES (1, 'tabitha@example.com', '#{reminders_digest}', #{time}, #{time});
      SQL
      food_storage_sql: <<~SQL.squish,
        INSERT INTO users (id, email_address, password_digest, created_at, updated_at)
        VALUES (9, 'tabitha@example.com', '#{food_storage_digest}', #{time}, #{time});
        INSERT INTO push_subscriptions (id, user_id, endpoint, p256dh_key, auth_key, created_at, updated_at)
        VALUES (2, 9, 'https://web.push.apple.com/food', 'p256dh', 'auth', #{time}, #{time});
      SQL
    )

    user = User.sole
    expect(user.authenticate("reminders password")).to eq(user)
    expect(user.push_subscriptions.sole).to have_attributes(app: "food_storage",
      endpoint: "https://web.push.apple.com/food")
  end

  it "adds a person only in Food Storage as a new user with their Food Storage password" do
    import(food_storage_sql: <<~SQL.squish)
      INSERT INTO users (id, email_address, password_digest, created_at, updated_at)
      VALUES (9, 'conrad@example.com', '#{food_storage_digest}', #{time}, #{time});
    SQL

    user = User.sole
    expect(user.email_address).to eq("conrad@example.com")
    expect(user.authenticate("food storage password")).to eq(user)
  end

  it "copies Food Storage's inventory under its ids" do
    import(food_storage_sql: <<~SQL.squish)
      INSERT INTO categories (id, name, created_at, updated_at) VALUES (2, 'Grains', #{time}, #{time});
      INSERT INTO foods (id, category_id, name, unit, yearly_amount_per_person, target_months, package_amount,
        package_price, created_at, updated_at)
      VALUES (3, 2, 'Wheat', 'lbs', 150, 12, 45, 31.5, #{time}, #{time});
      INSERT INTO items (id, food_id, description, amount, expires_on, created_at, updated_at)
      VALUES (4, 3, 'Hard Red Wheat', 45, '2040-01-01', #{time}, #{time});
      INSERT INTO people (id, name, calories_per_day, created_at, updated_at) VALUES (5, 'Adult', 2000, #{time}, #{time});
      INSERT INTO household_supplies (id, name, quantity_to_store, created_at, updated_at)
      VALUES (6, 'Bar Soap', '12 bars', #{time}, #{time});
    SQL

    expect(FoodStorage::Item.sole).to have_attributes(id: 4, amount: 45, expires_on: Date.new(2040, 1, 1))
    expect(FoodStorage::Item.sole.food).to have_attributes(id: 3, name: "Wheat", package_price: 31.5)
    expect(FoodStorage::Item.sole.food.category).to have_attributes(id: 2, name: "Grains")
    expect(FoodStorage::Person.sole).to have_attributes(id: 5, calories_per_day: 2000)
    expect(FoodStorage::HouseholdSupply.sole).to have_attributes(id: 6, quantity_to_store: "12 bars")
  end

  context "when Hearth already has users" do
    it "refuses, and imports nothing" do
      create(:user)

      categories = "INSERT INTO categories (name, created_at, updated_at) VALUES ('Grains', #{time}, #{time})"

      expect { import(food_storage_sql: categories) }.to raise_error(/already has data/)
      expect(FoodStorage::Category.count).to eq(0)
    end
  end

  context "when Hearth already has reminders read from the vault" do
    it "refuses" do
      create(:reminder)

      expect { import }.to raise_error(/already has data/)
    end
  end
end
