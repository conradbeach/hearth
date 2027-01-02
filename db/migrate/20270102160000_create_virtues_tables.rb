class CreateVirtuesTables < ActiveRecord::Migration[8.1]
  def change
    create_table :virtues_virtues do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :question, null: false
      t.integer :position, null: false
      t.datetime :retired_at
      t.timestamps
    end

    create_table :virtues_ratings do |t|
      t.references :virtue, null: false, foreign_key: { to_table: :virtues_virtues }, index: false
      t.date :rated_on, null: false
      # Null when the day gave no opportunity to practice the virtue.
      t.integer :score
      t.text :note
      t.timestamps
      t.index [:virtue_id, :rated_on], unique: true
    end
  end
end
