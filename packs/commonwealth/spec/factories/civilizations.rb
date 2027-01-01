FactoryBot.define do
  factory :civilization, class: "Commonwealth::Civilization" do
    user
    name { "New Haven" }
  end
end
