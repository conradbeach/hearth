class ApplicationController < ActionController::Base
  include Authentication
  include CurrentApp

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  # Each app's pages, sign-in included, look like that app.
  layout -> { Current.app.to_s }
end
