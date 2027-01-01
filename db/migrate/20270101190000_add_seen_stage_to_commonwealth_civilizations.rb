class AddSeenStageToCommonwealthCivilizations < ActiveRecord::Migration[8.1]
  def change
    add_column :commonwealth_civilizations, :seen_stage, :integer, null: false, default: 1
  end
end
