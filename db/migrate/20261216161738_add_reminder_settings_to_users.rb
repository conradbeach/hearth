class AddReminderSettingsToUsers < ActiveRecord::Migration[8.1]
  def change
    change_table :users, bulk: true do |t|
      t.json :note_folders, default: [], null: false
      t.json :ignored_folders, default: [], null: false
      t.integer :overdue_after_hours, default: 24, null: false
      t.string :reminders_note
      t.string :api_token, index: { unique: true }
      t.string :reminder_filter, default: "all", null: false
    end
  end
end
