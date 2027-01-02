require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
# require "action_mailer/railtie"
# require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Hearth
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: ["assets", "tasks"])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = "Mountain Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Each app's hostname. Production's come from the deploy; *.localhost reaches this machine in development.
    config.x.app_hosts = {
      reminders: ENV.fetch("REMINDERS_HOST", "reminders.localhost"),
      food_storage: ENV.fetch("FOOD_STORAGE_HOST", "food-storage.localhost"),
      commonwealth: ENV.fetch("COMMONWEALTH_HOST", "commonwealth.localhost"),
      virtues: ENV.fetch("VIRTUES_HOST", "virtues.localhost"),
    }
    # Apps that answer only requests from the tailnet. See production.rb.
    config.x.tailnet_only_apps = []

    # Madmin and Action Text require Active Storage, but nothing here has attachments. Its routes would let anyone
    # upload files without signing in, and Reminders' host is on the internet.
    config.active_storage.variant_processor = :disabled
    config.active_storage.draw_routes = false

    # Don't generate system test files.
    config.generators.system_tests = nil

    # Mission Control requires signing in through ApplicationController instead of HTTP basic auth.
    config.mission_control.jobs.base_controller_class = "ApplicationController"
    config.mission_control.jobs.http_basic_auth_enabled = false

    # Food Storage's Madmin resources are a root namespace, like Madmin's own app/madmin/resources.
    config.eager_load_paths << root.join("packs/food_storage/app/madmin/resources")
  end
end
