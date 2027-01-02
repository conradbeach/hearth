scope module: :commonwealth do
  resource :civilization, only: [:new, :create]
  resource :succession, only: :create
  resources :constructions, only: :create
  resources :technologies, only: :index
  resources :discoveries, only: :create
  resource :chronicle, only: :show

  root "civilizations#show", as: :commonwealth_root
end
