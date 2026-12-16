class Madmin::DashboardController < Madmin::ApplicationController
  helper FoodStorage::InventoryHelper

  def show
    @expiring_items = FoodStorage::Item.expiring_soon.includes(:food)
    @household_size = FoodStorage::Person.household_size
    @foods = FoodStorage::Food.includes(:items).order(:name)
  end
end
