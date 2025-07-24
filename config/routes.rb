Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  
  # Platform Admin Routes
  namespace :platform_admins do
    root 'dashboard#index'
    get 'dashboard', to: 'dashboard#index'
    resources :organizations
    resources :users
    resources :roles
  end

  # Organization Routes
  namespace :organizations do
    # Organization Admin Routes
    namespace :organization_admins do
      root 'dashboard#index'
      get 'dashboard', to: 'dashboard#index'
      resources :users
      resources :locations
      resources :roles
      resources :settings, only: [:index, :update]
    end

    # Team Member Routes
    namespace :team_members do
      root 'dashboard#index'
      get 'dashboard', to: 'dashboard#index'
      resources :team, only: [:index, :show]
      resources :tasks, only: [:index, :show, :update]
      resources :reports, only: [:index, :new, :create, :show]
      resources :schedules, only: [:index, :show]
    end
  end


  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Root route - will redirect based on user role
  root "home#index"
end
