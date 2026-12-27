class AddNotesToFoodStorageCategoriesAndFoods < ActiveRecord::Migration[8.1]
  def change
    add_column :food_storage_categories, :notes, :text
    add_column :food_storage_foods, :notes, :text
  end
end
