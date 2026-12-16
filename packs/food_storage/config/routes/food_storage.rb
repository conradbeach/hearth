namespace :madmin do
  namespace :food_storage do
    resources :categories
    resources :foods
    resources :household_supplies
    resources :items
    resources :people
  end
  resources :users
  root to: "dashboard#show"
end

get "/", to: redirect("/madmin")
