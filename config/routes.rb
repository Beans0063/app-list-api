Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  get "up" => "rails/health#show", as: :rails_health_check

  resources :apps, only: [ :index, :show ]

  # Catch all unmatched routes and return a JSON 404
  match "*unmatched", to: "application#not_found", via: :all
end
