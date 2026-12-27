class FoodStorage::PersonResource < Madmin::Resource
  attribute :id, form: false, index: false
  attribute :name
  attribute :calories_per_day, index: true
  attribute :created_at, form: false, index: false
  attribute :updated_at, form: false, index: false

  collection_action do
    link_to "Calorie needs by age", madmin_calorie_needs_path, class: "btn btn-secondary"
  end

  def self.display_name(record) = record.name
end
