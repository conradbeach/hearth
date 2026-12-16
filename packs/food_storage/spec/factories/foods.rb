FactoryBot.define do
  factory :food, class: "FoodStorage::Food" do
    category
    sequence(:name) { |n| "Food #{n}" }
    unit { "lbs" }
  end
end
