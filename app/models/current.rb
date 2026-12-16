class Current < ActiveSupport::CurrentAttributes
  # A browser signs in with a session; the API's clients authenticate as a user with their token.
  attribute :session, :user
  # The app the request's host belongs to.
  attribute :app

  def session=(session)
    super
    self.user = session&.user
  end
end
