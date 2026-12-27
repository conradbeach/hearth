class MoveFoodStorageNotesToActionText < ActiveRecord::Migration[8.1]
  def up
    move_notes("food_storage_categories", "FoodStorage::Category")
    move_notes("food_storage_foods", "FoodStorage::Food")

    remove_column :food_storage_categories, :notes
    remove_column :food_storage_foods, :notes
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def move_notes(table, record_type)
    select_rows("SELECT id, notes FROM #{table} WHERE notes <> ''").each do |record_id, notes|
      body = "<div>#{ERB::Util.html_escape(notes).gsub(/\r?\n/, '<br>')}</div>"
      ActionText::RichText.insert!({ record_type:, record_id:, name: "notes", body: })
    end
  end
end
