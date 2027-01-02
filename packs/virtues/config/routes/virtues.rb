scope module: :virtues do
  resources :virtues, except: [:show, :destroy] do
    resource :rating, only: [:edit, :update]
    resource :position, only: :update
    resource :retirement, only: [:create, :destroy]
  end
  resource :report, only: :show
  resources :notes, only: :index

  root "check_ins#show", as: :virtues_root
end
