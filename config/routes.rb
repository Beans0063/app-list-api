Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  get "up" => "rails/health#show", as: :rails_health_check

  resources :apps, only: [ :index, :show ]

  # Catch all unmatched routes and return a JSON 404.
  # Root must be listed explicitly — the glob "*unmatched" requires at least
  # one path segment and won't match "/".
  root to: "application#not_found"
  match "*unmatched", to: "application#not_found", via: :all
end
