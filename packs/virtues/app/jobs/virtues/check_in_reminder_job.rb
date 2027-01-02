class Virtues::CheckInReminderJob < ApplicationJob
  def perform
    Virtues::CheckIn.send_reminders
  end
end
