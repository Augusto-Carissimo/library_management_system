Rails.application.routes.draw do
  get '/health', to: proc { [200, {}, ['OK']] }

  namespace :api do
    namespace :v1 do
      resources :books, only: %i[index show]
    end
  end

  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }
end
