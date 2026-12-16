# The API: the actions a controller names accept a user's API token as JSON. Everything else needs a browser session.
module Reminders::TokenAuthentication
  extend ActiveSupport::Concern

  included do
    class_attribute :token_actions, default: []
    # Cookies don't authenticate a request with a token, so forged requests can't use them.
    skip_forgery_protection if: :token_request?
  end

  class_methods do
    def allow_token_authentication(only:)
      self.token_actions = Array(only).map(&:to_s)
    end
  end

  private

  def require_authentication
    if token_request?
      authenticate_by_token || request_http_token_authentication
    else
      super
    end
  end

  def token_request?
    token_actions.include?(action_name) && request.format.json? && request.authorization.to_s.start_with?("Bearer ")
  end

  def authenticate_by_token
    authenticate_with_http_token { |token| Current.user = ReminderSettings.find_by(api_token: token)&.user }
  end
end
