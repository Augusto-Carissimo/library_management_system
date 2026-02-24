Rails.application.routes.draw do
  get '/health', to: proc { [200, {}, ['OK']] }

  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }
end
