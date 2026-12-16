# Each app's manifest and service worker, at the same paths on every app's host, so each installs as its own PWA.
class PwaController < ApplicationController
  allow_unauthenticated_access
  skip_forgery_protection

  def manifest
    render template: "#{Current.app}/pwa/manifest", layout: false
  end

  def service_worker
    render template: "#{Current.app}/pwa/service-worker", layout: false
  end
end
