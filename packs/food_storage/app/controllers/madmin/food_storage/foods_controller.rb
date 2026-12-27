class Madmin::FoodStorage::FoodsController < Madmin::ResourceController
  include Madmin::FoodStorage::DeletesSelected

  private

  def scoped_resources = super.includes(:category)
end
