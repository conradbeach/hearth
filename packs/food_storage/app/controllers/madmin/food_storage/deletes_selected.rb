# Deletes the records checked in a table, or the one whose Delete button was pressed, and returns to the table.
module Madmin::FoodStorage::DeletesSelected
  extend ActiveSupport::Concern

  included do
    skip_before_action :set_record, only: :destroy_selected
  end

  def destroy_selected
    deleted, kept = resource.model.where(id: params[:ids]).partition(&:destroy)

    redirect_back_or_to resource.index_path, status: :see_other,
      notice: deletion_notice(deleted), alert: kept.map { deletion_error(it) }.join(" ").presence
  end

  private

  # Deleting everything on the last page leaves it past the end, so show the new last page.
  def paginate_collection(collection)
    page, records = super
    return [page, records] unless page.overflow?

    paginate(collection, page: page.last, per_page: page.per_page)
  end

  def deletion_notice(records)
    "#{helpers.pluralize(records.size, resource.friendly_name.downcase)} deleted." if records.any?
  end

  def deletion_error(record)
    "#{resource.display_name(record)}: #{record.errors.full_messages.to_sentence}."
  end
end
