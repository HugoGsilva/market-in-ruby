Rails.application.routes.draw do
   mount Rswag::Ui::Engine => "/api-docs"
   mount Rswag::Api::Engine => "/api-docs"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes with versioning
  namespace :api do
    namespace :v1 do
      # Authentication
      post "auth/login", to: "authentication#login"

      # Users (full CRUD for admin)
      resources :users, only: [ :index, :show, :create, :update, :destroy ]

      # Genres (CRUD - admin only for CUD)
      resources :genres, only: [ :index, :show, :create, :update, :destroy ]

      # Games (CRUD with developer ownership)
      resources :games, only: [ :index, :show, :create, :update, :destroy ] do
        # Nested reviews for a specific game
        resources :reviews, only: [ :index, :create ], module: :games
      end

      # Standalone reviews (for update/delete by ID)
      resources :reviews, only: [ :update, :destroy ]

      # Library entries (user's game library)
      resources :library_entries, only: [ :index, :create ]
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
