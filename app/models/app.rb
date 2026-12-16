# One of the family's apps. Each has a hostname of its own, so it installs as its own PWA, with its own service worker,
# cookies, and notification permission, and is drawn its own routes.
App = Data.define(:name, :host) do
  def self.all
    Rails.configuration.x.app_hosts.map { |name, host| new(name:, host:) }
  end

  def self.find(name)
    all.find { it.name == name.to_sym } or raise KeyError, "No app named #{name}"
  end

  def self.for_host(host)
    all.find { it.host == host }
  end

  # A routing constraint: the app's routes answer only requests for its host, and only from the tailnet if it's
  # tailnet-only.
  def matches?(request)
    request.host == host && (!tailnet_only? || request.headers["Tailscale-User-Login"].present?)
  end

  def tailnet_only?
    Rails.configuration.x.tailnet_only_apps.include?(name)
  end

  # The key pair that signs the app's push notifications. A subscription made on the app's host only accepts
  # notifications signed with it.
  def vapid
    Rails.application.credentials.vapid&.dig(name)
  end

  delegate :to_s, to: :name
end
