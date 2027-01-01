class CreateCommonwealthCivilizations < ActiveRecord::Migration[8.1]
  def change
    create_table :commonwealth_civilizations do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :name, null: false
      t.json :quantities, null: false
      t.json :discoveries, default: [], null: false
      # When the quantities were true. Everything since is worked out from them.
      t.datetime :quantities_at, null: false
      t.datetime :seen_at, null: false
      t.timestamps
    end
  end
end
