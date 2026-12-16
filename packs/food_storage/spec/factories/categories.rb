FactoryBot.define do
  factory :category, class: "FoodStorage::Category" do
    sequence(:name) { |n| "Category #{n}" }
  end
end
