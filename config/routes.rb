Rails.application.routes.draw do
  root "homes#show"
  get "up" => "rails/health#show", as: :rails_health_check

  resource :dashboard, only: :show
  resources :shouts, only: :show
  resources :text_shouts, only: :create
  resources :photo_shouts, only: %i[create show]
  resources :hashtags, only: :show
  resource :search, only: :show

  resource :session, only: %i[new create destroy]
  resources :users, only: %i[index new create show] do
    post "follow" => "following_relationships#create"
    delete "unfollow" => "following_relationships#destroy"
  end
end
