class CreateFoodStorageTables < ActiveRecord::Migration[8.1]
  def change
    create_table :food_storage_categories do |t|
      t.string :name, null: false, index: { unique: true }
      t.timestamps
    end

    create_table :food_storage_foods do |t|
      t.references :category, null: false, foreign_key: { to_table: :food_storage_categories }
      t.string :name, null: false, index: { unique: true }
      t.string :unit, default: "lbs", null: false
      t.decimal :yearly_amount_per_person, precision: 14, scale: 4
      t.integer :target_months, default: 12, null: false
      t.decimal :package_amount, precision: 14, scale: 4
      t.decimal :package_price, precision: 10, scale: 2
      t.timestamps
    end

    create_table :food_storage_items do |t|
      t.references :food, null: false, foreign_key: { to_table: :food_storage_foods }
      t.string :description
      t.decimal :amount, precision: 14, scale: 4
      t.date :expires_on, index: true
      t.datetime :expiration_notified_at
      t.timestamps
    end

    create_table :food_storage_people do |t|
      t.string :name, null: false
      t.integer :calories_per_day, null: false
      t.timestamps
    end

    create_table :food_storage_household_supplies do |t|
      t.string :name, null: false
      t.string :quantity_to_store
      t.timestamps
    end
  end
end
