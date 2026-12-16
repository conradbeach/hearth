# The apps are told apart by host, so pages are visited at the app's host on the test server's port.
Capybara.always_include_port = true

# Find buttons and links by their aria-label, like the icon-only Done button.
Capybara.enable_aria_label = true

RSpec.configure do |config|
  config.before(type: :system) do
    driven_by :playwright, options: {
      browser_type: :chromium,
      headless: true,
      # Like the phones the app is used on, so swipes can be tested with touch.
      hasTouch: true,
      playwright_cli_executable_path: Rails.root.join("node_modules/.bin/playwright").to_s,
    }
  end
end
