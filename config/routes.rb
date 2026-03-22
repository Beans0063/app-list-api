Rails.application.routes.draw do
  get "up" => "health#show", as: :rails_health_check

  namespace :v1 do
    resources :apps, only: [ :index, :show ]
  end

  # Catch all unmatched routes and return a JSON 404.
  # Root must be listed explicitly — the glob "*unmatched" requires at least
  # one path segment and won't match "/".
  root to: "application#not_found"
  match "*unmatched", to: "application#not_found", via: :all
end
