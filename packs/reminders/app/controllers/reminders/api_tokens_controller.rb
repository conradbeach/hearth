class Reminders::ApiTokensController < ApplicationController
  def create
    Current.user.reminder_settings.regenerate_api_token
    redirect_to settings_path(anchor: "api-token"), notice: "Your API token is replaced."
  end
end
