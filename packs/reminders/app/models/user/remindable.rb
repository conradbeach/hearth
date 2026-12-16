# A user's reminders, from the folders their Reminders settings name.
module User::Remindable
  extend ActiveSupport::Concern

  included do
    has_one :reminder_settings, dependent: :destroy
    has_many :completions, class_name: "Reminder::Completion", dependent: :destroy
  end

  # Built with the defaults until the user first changes a setting.
  def reminder_settings
    super || build_reminder_settings
  end

  # Reminders from notes anywhere inside the user's folders, other than the ignored ones.
  def reminders
    reminders_including_completed.incomplete
  end

  def reminders_including_completed
    Reminder.in_vault.in_folders(reminder_settings.note_folders).outside_folders(reminder_settings.ignored_folders)
  end
end
