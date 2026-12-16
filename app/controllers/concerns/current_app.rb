# Tells which app a request is for from its host.
module CurrentApp
  extend ActiveSupport::Concern

  included do
    before_action { Current.app = App.for_host(request.host) }
  end
end
