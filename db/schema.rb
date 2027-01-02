# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2027_01_02_160000) do
  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "commonwealth_civilizations", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.json "quantities", null: false
    t.json "discoveries", default: [], null: false
    t.datetime "quantities_at", null: false
    t.datetime "seen_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "seen_stage", default: 1, null: false
    t.integer "predecessors", default: 0, null: false
    t.index ["user_id"], name: "index_commonwealth_civilizations_on_user_id", unique: true
  end

  create_table "food_storage_categories", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_food_storage_categories_on_name", unique: true
  end

  create_table "food_storage_foods", force: :cascade do |t|
    t.integer "category_id", null: false
    t.string "name", null: false
    t.string "unit", default: "lbs", null: false
    t.decimal "yearly_amount_per_person", precision: 14, scale: 4
    t.integer "target_months", default: 12, null: false
    t.decimal "package_amount", precision: 14, scale: 4
    t.decimal "package_price", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_food_storage_foods_on_category_id"
    t.index ["name"], name: "index_food_storage_foods_on_name", unique: true
  end

  create_table "food_storage_household_supplies", force: :cascade do |t|
    t.string "name", null: false
    t.string "quantity_to_store"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "food_storage_items", force: :cascade do |t|
    t.integer "food_id", null: false
    t.string "description"
    t.decimal "amount", precision: 14, scale: 4
    t.date "expires_on"
    t.datetime "expiration_notified_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_on"], name: "index_food_storage_items_on_expires_on"
    t.index ["food_id"], name: "index_food_storage_items_on_food_id"
  end

  create_table "food_storage_people", force: :cascade do |t|
    t.string "name", null: false
    t.integer "calories_per_day", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "push_deliveries", force: :cascade do |t|
    t.integer "push_subscription_id", null: false
    t.integer "reminder_id"
    t.string "title", null: false
    t.string "receipt_token"
    t.datetime "accepted_at"
    t.datetime "received_at"
    t.datetime "shown_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["push_subscription_id"], name: "index_push_deliveries_on_push_subscription_id"
    t.index ["receipt_token"], name: "index_push_deliveries_on_receipt_token", unique: true
    t.index ["reminder_id"], name: "index_push_deliveries_on_reminder_id"
  end

  create_table "push_subscriptions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "app", null: false
    t.string "endpoint", null: false
    t.string "p256dh_key", null: false
    t.string "auth_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["endpoint"], name: "index_push_subscriptions_on_endpoint", unique: true
    t.index ["user_id"], name: "index_push_subscriptions_on_user_id"
  end

  create_table "reminder_completions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "reminder_id", null: false
    t.string "text", null: false
    t.string "note_path", null: false
    t.string "heading"
    t.string "block_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reminder_id"], name: "index_reminder_completions_on_reminder_id"
    t.index ["user_id", "created_at"], name: "index_reminder_completions_on_user_id_and_created_at"
  end

  create_table "reminder_settings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.json "note_folders", default: [], null: false
    t.json "ignored_folders", default: [], null: false
    t.integer "overdue_after_hours", default: 24, null: false
    t.string "reminders_note"
    t.string "api_token"
    t.string "reminder_filter", default: "all", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["api_token"], name: "index_reminder_settings_on_api_token", unique: true
    t.index ["user_id"], name: "index_reminder_settings_on_user_id", unique: true
  end

  create_table "reminders", force: :cascade do |t|
    t.string "note_path", null: false
    t.string "line", null: false
    t.string "heading"
    t.string "block_id"
    t.string "directive", null: false
    t.text "notes"
    t.datetime "remind_at"
    t.date "starts_on"
    t.date "ends_on"
    t.datetime "notified_at"
    t.datetime "missing_since"
    t.datetime "completed_at"
    t.datetime "undoable_until"
    t.datetime "undo_remind_at"
    t.datetime "undo_notified_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["block_id"], name: "index_reminders_on_block_id", unique: true
    t.index ["remind_at"], name: "index_reminders_on_remind_at"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "virtues_ratings", force: :cascade do |t|
    t.integer "virtue_id", null: false
    t.date "rated_on", null: false
    t.integer "score"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["virtue_id", "rated_on"], name: "index_virtues_ratings_on_virtue_id_and_rated_on", unique: true
  end

  create_table "virtues_virtues", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "name", null: false
    t.string "question", null: false
    t.integer "position", null: false
    t.datetime "retired_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_virtues_virtues_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "commonwealth_civilizations", "users"
  add_foreign_key "food_storage_foods", "food_storage_categories", column: "category_id"
  add_foreign_key "food_storage_items", "food_storage_foods", column: "food_id"
  add_foreign_key "push_deliveries", "push_subscriptions", on_delete: :cascade
  add_foreign_key "push_deliveries", "reminders", on_delete: :nullify
  add_foreign_key "push_subscriptions", "users"
  add_foreign_key "reminder_completions", "users"
  add_foreign_key "reminder_settings", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "virtues_ratings", "virtues_virtues", column: "virtue_id"
  add_foreign_key "virtues_virtues", "users"
end
