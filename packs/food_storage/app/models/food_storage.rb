# Our family's long-term food storage: what we have, when it expires, and how far it goes for the household.
module FoodStorage
  def self.table_name_prefix = "food_storage_"

  # Params, partials, and route names leave out the namespace: an item's params are `item`, not `food_storage_item`.
  def self.use_relative_model_naming? = true
end
