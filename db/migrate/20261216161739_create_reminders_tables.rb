class CreateRemindersTables < ActiveRecord::Migration[8.1]
  def change
    create_table :reminders do |t|
      t.string :note_path, null: false
      t.string :line, null: false
      t.string :heading
      t.string :block_id, index: { unique: true }
      t.string :directive, null: false
      t.text :notes
      t.datetime :remind_at, index: true
      t.date :starts_on
      t.date :ends_on
      t.datetime :notified_at
      t.datetime :missing_since
      t.datetime :completed_at
      t.datetime :undoable_until
      t.datetime :undo_remind_at
      t.datetime :undo_notified_at
      t.timestamps
    end

    create_table :reminder_completions do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.integer :reminder_id, null: false, index: true
      t.string :text, null: false
      t.string :note_path, null: false
      t.string :heading
      t.string :block_id
      t.timestamps
      t.index [:user_id, :created_at]
    end

    create_table :push_deliveries do |t|
      t.references :push_subscription, null: false, foreign_key: { on_delete: :cascade }
      t.references :reminder, foreign_key: { on_delete: :nullify }
      t.string :title, null: false
      t.string :receipt_token, index: { unique: true }
      t.datetime :accepted_at
      t.datetime :received_at
      t.datetime :shown_at
      t.timestamps
    end
  end
end
