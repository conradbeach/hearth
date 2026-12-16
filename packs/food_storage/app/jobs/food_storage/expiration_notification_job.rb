class FoodStorage::ExpirationNotificationJob < ApplicationJob
  def perform
    FoodStorage::Item.send_expiration_notices
  end
end
