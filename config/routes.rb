Rails.application.routes.draw do
  devise_for :users

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # API versioning with namespace
  namespace :api do
    # Route concern for commentable resources (DRY principle)
    concern :commentable do
      resources :comments, only: [:index, :create, :destroy]
    end

    # Version 1 API
    namespace :v1 do
      # Authentication endpoints
      post 'auth/login', to: 'auth#login'
      post 'auth/logout', to: 'auth#logout'
      post 'auth/signup', to: 'auth#signup'
      post 'auth/password/reset', to: 'auth#password_reset'

      # Users resource
      resources :users, only: [:index, :show, :update, :destroy]

      # Tasks resource with nested comments and custom actions
      resources :tasks, concerns: :commentable do
        # Member routes (require task ID)
        member do
          post :assign
          post :complete
          post :export
        end

        # Collection routes (no task ID)
        collection do
          get :dashboard
          get :overdue
        end
      end
    end

    # Version 2 API (demonstrates versioning with camelCase responses)
    namespace :v2 do
      resources :tasks, only: [:index, :show]
    end
  end

  # Custom error pages for API (handled in ApplicationController)
  # 404, 500 errors return JSON responses
end
