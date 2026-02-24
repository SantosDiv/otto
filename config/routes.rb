Rails.application.routes.draw do
  devise_for :psychologists
  authenticated :psychologist do
    root "dashboard#index", as: :authenticated_root
  end

  root "home#index"
  get "dashboard" => "dashboard#index"
  get "meus-atendimentos" => "google_calendars#show", as: :appointments
  get "metrics/performance" => "performance_metrics#show"
  get "google_calendar/connect" => "google_calendars#connect", as: :connect_google_calendar
  get "google_calendar/callback" => "google_calendars#callback", as: :google_calendar_callback
  post "google_calendar/sync" => "google_calendars#sync", as: :sync_google_calendar
  delete "google_calendar/disconnect" => "google_calendars#disconnect", as: :disconnect_google_calendar
  resources :agent_messages, only: :create
  resources :patients do
    member do
      patch :erase_personal_data
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

end
