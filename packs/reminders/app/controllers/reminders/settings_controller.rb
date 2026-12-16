class Reminders::SettingsController < ApplicationController
  before_action :set_settings

  def show; end

  def update
    if @settings.update(settings_params)
      redirect_to settings_path, notice: "Your settings are saved."
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def set_settings
    @settings = Current.user.reminder_settings
  end

  def settings_params
    params.expect(reminder_settings: [:note_folders, :ignored_folders, :overdue_after_hours, :reminders_note])
      .tap do |settings|
        [:note_folders, :ignored_folders].each { settings[it] = settings[it].split(/\R/) if settings.key?(it) }
      end
  end
end
