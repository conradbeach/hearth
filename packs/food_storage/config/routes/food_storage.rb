namespace :madmin do
  namespace :food_storage do
    resources :categories
    resources :foods do
      delete :destroy_selected, on: :collection
    end
    resources :household_supplies
    resources :items do
      delete :destroy_selected, on: :collection
    end
    resources :people
  end
  resources :users
  root to: "dashboard#show"
end

get "/", to: redirect("/madmin")
