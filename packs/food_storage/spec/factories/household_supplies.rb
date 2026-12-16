FactoryBot.define do
  factory :household_supply, class: "FoodStorage::HouseholdSupply" do
    name { "Bar Soap" }
    quantity_to_store { "12 bars" }
  end
end
