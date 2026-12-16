# One notification sent to one device, tracked from the push service accepting it to the device receiving and
# showing it, so a notification that never appeared shows where it was lost. The device reports back with the
# receipt token sent in the notification.
class PushDelivery < ApplicationRecord
  STAGES = ["received", "shown"].freeze

  belongs_to :push_subscription
  belongs_to :reminder, optional: true
  has_secure_token :receipt_token

  # Returns whether any of the subscriptions accepted the notification.
  def self.deliver_to_all(subscriptions, title:, path:, reminder: nil)
    subscriptions.for_app(:reminders).find_each.map { deliver(it, title:, path:, reminder:) }.any?
  end

  # Returns whether the push service accepted the notification. A reminder's notification has a button to mark it
  # done. It's sent as urgent, since a reminder is only useful on time: push services may hold back other
  # notifications to save a device's battery.
  def self.deliver(subscription, title:, path:, reminder: nil)
    delivery = create!(push_subscription: subscription, title:, reminder:)
    return false unless subscription.push(delivery.message(path:), urgency: "high")

    delivery.update!(accepted_at: Time.current)
    Rails.logger.info("Push #{delivery.id} to subscription #{subscription.id} accepted")
    true
  end

  def receipt_path
    Rails.application.routes.url_helpers.push_delivery_receipt_path(receipt_token)
  end

  # What the service worker shows. The notification opens path when tapped.
  def message(path:)
    { title:, options: notification_options(path:), receipt: receipt_path }
  end

  # Marks the reminder done from its notification, as its recipient, unless that's already happened: a repeating
  # reminder marked done moves on to its next occurrence, which a second tap mustn't skip too, and a one-off one
  # stays done, maybe tapped on another device.
  def complete_reminder
    reminder = push_subscription.user.reminders_including_completed.find(reminder_id)
    reminder.complete(by: push_subscription.user) if reminder.notified_at && !reminder.completed_at
  end

  def receive(stage)
    update!("#{stage}_at": Time.current)
  end

  private

  def notification_options(path:)
    return { data: { path: } } unless reminder

    completion = Rails.application.routes.url_helpers.push_delivery_completion_path(receipt_token)
    { data: { path:, completion: }, actions: [{ action: "complete", title: "Done" }] }
  end
end
