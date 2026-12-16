class MoveReminderSettingsOffUsers < ActiveRecord::Migration[8.1]
  def up
    create_table :reminder_settings do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.json :note_folders, default: [], null: false
      t.json :ignored_folders, default: [], null: false
      t.integer :overdue_after_hours, default: 24, null: false
      t.string :reminders_note
      t.string :api_token, index: { unique: true }
      t.string :reminder_filter, default: "all", null: false
      t.timestamps
    end

    execute <<~SQL.squish
      INSERT INTO reminder_settings (user_id, note_folders, ignored_folders, overdue_after_hours, reminders_note,
        api_token, reminder_filter, created_at, updated_at)
      SELECT id, note_folders, ignored_folders, overdue_after_hours, reminders_note, api_token, reminder_filter,
        created_at, updated_at
      FROM users
    SQL

    remove_index :users, :api_token
    remove_columns :users, :note_folders, :ignored_folders, :overdue_after_hours, :reminders_note, :api_token,
      :reminder_filter
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
