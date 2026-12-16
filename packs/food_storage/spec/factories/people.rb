FactoryBot.define do
  factory :person, class: "FoodStorage::Person" do
    name { "Adult" }
    calories_per_day { 2000 }
  end
end
