Rails.application.routes.draw do
  devise_for :users
  require "sidekiq/web"

  # Define your application routes per the DSL in
  # https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions,
  # otherwise 500. Can be used by load balancers and uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "disputes#index"

  post "/webhooks/disputes", to: "webhooks/disputes#create"

  namespace :webhooks do
    resources :disputes, only: [:create]
  end

  get "/reports/daily_dispute_volume", to: "reports#daily_dispute_volume"
  get "/reports/time_to_decision", to: "reports#time_to_decision"

  resources :disputes, only: [:index, :show] do
    member do
      post :transition
      post :add_evidence
    end
    resources :evidences, only: [:destroy], controller: "disputes/evidences", as: :evidence
  end
end
