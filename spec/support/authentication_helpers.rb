module AuthenticationHelpers
  def sign_in(user = create(:user), headers: {})
    post(session_path, params: { email_address: user.email_address, password: "password" }, headers:)
    user
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
