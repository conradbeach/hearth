class AddPredecessorsToCommonwealthCivilizations < ActiveRecord::Migration[8.1]
  def change
    # How many civilizations the user finished before this one.
    add_column :commonwealth_civilizations, :predecessors, :integer, null: false, default: 0
  end
end
