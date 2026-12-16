Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Every app's host signs in, subscribes to notifications, and installs the same way.
  constraints(->(request) { App.all.any? { it.matches?(request) } }) do
    resource :session
    resource :push_subscription, only: [:create, :destroy]
    get "manifest" => "pwa#manifest", as: :pwa_manifest
    get "service-worker" => "pwa#service_worker", as: :pwa_service_worker
    mount MissionControl::Jobs::Engine, at: "/jobs"
  end

  App.all.each do |app|
    constraints(app) { draw app.name }
  end
end
