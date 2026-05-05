Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  get "sign_in", to: "sessions#new", as: :sign_in
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy", as: :sign_out

  resources :registrations, only: %i[new create]

  namespace :customer, path: "portal" do
    root to: "dashboard#index"
    resource :household, only: %i[new create show edit update]
    resources :household_members, only: %i[index new create]
    resources :enrollments, only: %i[index show]
    resources :passes, only: [:index]
  end

  namespace :admin do
    root to: "dashboard#index"
    resources :locations
    resources :programs do
      resources :program_offerings, path: "offerings", except: %i[show destroy]
      resources :program_locations, path: "program-locations", except: %i[show destroy]
    end
  end

  # Staff portal (`Staff::` namespace avoids clashing with the `Location` model)
  namespace :staff, path: "staff" do
    get "sign_in", to: "sessions#new"
    post "sign_in", to: "sessions#create"

    root to: "dashboard#index"
    resources :purchasers, only: [:index]
    resources :locations, only: %i[index new create] do
      collection do
        post :switch
      end
    end
    resources :location_staffs, path: "team", only: %i[index new create]
    resources :redemptions, only: %i[index new create] do
      collection do
        post :lookup
      end
    end
  end

  namespace :webhooks do
    post "stripe", to: "stripe#create"
  end
end
