class Madmin::FoodStorage::FoodsController < Madmin::ResourceController
  include Madmin::FoodStorage::DeletesSelected

  private

  def scoped_resources = super.includes(:category)

  # The list shows every food on one page.
  def paginate_collection(collection) = paginate(collection, per_page: collection.count)
end
