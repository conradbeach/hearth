class Madmin::FoodStorage::ItemsController < Madmin::ResourceController
  include Madmin::FoodStorage::DeletesSelected

  def create
    @record = resource.model.new
    if save_record(resource_params)
      redirect_to after_create_path, notice: "#{resource.display_name(@record)} was added."
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    @record.destroy!
    redirect_to main_app.madmin_food_storage_food_path(@record.food), status: :see_other,
      notice: "#{resource.display_name(@record)} was deleted."
  end

  private

  def scoped_resources
    items = super.includes(:food)
    return items unless sort_column == "expires_on"

    # Items without an expiration date go last in either direction.
    items.reorder(FoodStorage::Item.arel_table[:expires_on].public_send(sort_direction).nulls_last)
  end

  def after_create_path
    if params[:add_another]
      main_app.new_madmin_food_storage_item_path(item: @record.copyable_attributes)
    else
      resource.show_path(@record)
    end
  end
end
