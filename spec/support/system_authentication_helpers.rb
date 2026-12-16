module SystemAuthenticationHelpers
  def sign_in_as(user)
    visit new_session_path
    fill_in "email_address", with: user.email_address
    fill_in "password", with: "password"
    click_on "Sign in"
    # Turbo disables the button while signing in, so its absence isn't enough: the browser has to have left the page.
    expect(page).to have_no_current_path(new_session_path)
  end
end

RSpec.configure do |config|
  config.include SystemAuthenticationHelpers, type: :system
end
