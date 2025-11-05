# Rails.application.routes.draw do
#   # get "notifications/create"
#   # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
#   post '/notifications', to: 'notifications#create'
#   mount ActionCable.server => '/cable'
#   # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
#   # Can be used by load balancers and uptime monitors to verify that the app is live.
#   get "up" => "rails/health#show", as: :rails_health_check

#   # Defines the root path route ("/")
#   # root "posts#index"
# end

Rails.application.routes.draw do
  resources :notifications, only: [:create, :index] do
    member do
      patch :read, to: 'notifications#mark_as_read'
      patch :accept, to: 'notifications#accept'      # ✅ Ruta correcta
      patch :reject, to: 'notifications#reject'      # ✅ Ruta correcta
    end
    collection do
      get 'unread/:receiver_id', to: 'notifications#unread'
    end
  end

  mount ActionCable.server => '/cable'
end
