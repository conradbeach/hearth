scope module: :reminders do
  resources :reminders, only: [:index, :create] do
    resource :completion, only: [:create, :destroy]
    resource :schedule, only: :update
  end
  resource :settings, only: [:show, :update]
  resource :guide, only: :show
  resource :reminder_filter, only: :update
  resource :api_token, only: :create
  resource :test_notification, only: :create
  resources :push_deliveries, only: [], param: :receipt_token do
    resource :receipt, only: :create, module: :push_deliveries
    resource :completion, only: :create, module: :push_deliveries
  end
  match "mcp" => "mcp#serve", via: [:get, :post, :delete]

  root "reminders#index"
end
