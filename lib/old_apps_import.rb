require "sqlite3"

# Copies the Reminders and Food Storage apps' databases, from before they moved into Hearth, into an empty Hearth
# database. Reminders' records keep their ids. Food Storage's users are matched to Reminders' by email address, and a
# person in both keeps Reminders' password.
class OldAppsImport
  FOOD_STORAGE_TABLES = ["categories", "foods", "items", "people", "household_supplies"].freeze

  def initialize(reminders:, food_storage:)
    @reminders = open_database(reminders)
    @food_storage = open_database(food_storage)
  end

  def run
    raise "Hearth already has data; import only into an empty database." if already_has_data?

    ActiveRecord::Base.transaction do
      import_reminders
      import_food_storage
    end
  end

  private

  def already_has_data?
    [User, Reminder, FoodStorage::Item].any?(&:exists?)
  end

  def import_reminders
    copy @reminders, "users", into: User
    copy @reminders, "push_subscriptions", into: PushSubscription, app: "reminders"
    copy @reminders, "reminders", into: Reminder
    copy @reminders, "reminder_completions", into: Reminder::Completion
    copy @reminders, "push_deliveries", into: PushDelivery
  end

  def import_food_storage
    user_ids = rows(@food_storage, "users").to_h { [it["id"], find_or_create_user(cast(it, User)).id] }
    copy @food_storage, "push_subscriptions", into: PushSubscription, app: "food_storage" do |subscription|
      subscription.except("id").merge("user_id" => user_ids.fetch(subscription["user_id"]))
    end

    FOOD_STORAGE_TABLES.each { copy @food_storage, it, into: "FoodStorage::#{it.classify}".constantize }
  end

  def find_or_create_user(row)
    User.find_or_create_by!(email_address: row["email_address"]) do |user|
      user.password_digest = row["password_digest"]
      user.created_at = row["created_at"]
    end
  end

  # Records are copied as they are, without validations or callbacks, after the block changes them.
  def copy(database, table, into:, **attributes)
    records = rows(database, table).map { cast(it, into).merge(attributes.stringify_keys) }
    records = records.map { yield it } if block_given?
    into.insert_all!(records) if records.any? # rubocop:disable Rails/SkipsModelValidations
  end

  # SQLite hands back every value as stored, as text where it isn't a number. Times are stored in UTC, but would be
  # read in the app's time zone, and JSON text would be stored as a JSON string.
  def cast(row, model)
    row.to_h do |column, value|
      [column, value.is_a?(String) ? cast_text(value, model.columns_hash[column]&.type) : value]
    end
  end

  def cast_text(value, type)
    case type
    when :datetime then Time.find_zone("UTC").parse(value)
    when :json then JSON.parse(value)
    else value
    end
  end

  def rows(database, table)
    database.execute("SELECT * FROM #{table}")
  end

  def open_database(path)
    SQLite3::Database.new(path.to_s, readonly: true, results_as_hash: true)
  end
end
