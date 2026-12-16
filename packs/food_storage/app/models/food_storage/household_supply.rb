class FoodStorage::HouseholdSupply < ApplicationRecord
  validates :name, presence: true
end
