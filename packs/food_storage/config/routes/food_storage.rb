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
  get "calorie_needs", to: "reference_pages#calorie_needs"
  get "byu_guide", to: "reference_pages#byu_guide"
  root to: "dashboard#show"
end

get "/", to: redirect("/madmin")
