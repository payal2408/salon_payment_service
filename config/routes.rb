Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :payments, only: [:index, :show, :create] do
        member do
          post :refund
        end
        collection do
          get 'appointment/:appointment_id', to: 'payments#by_appointment'
        end
      end

      resources :invoices, only: [:show]

      # Stripe webhook endpoint — no JWT auth required, verified via Stripe signature
      post 'webhooks/stripe', to: 'webhooks#stripe'
    end
  end

  get '/health', to: proc { [200, {}, [{ status: 'ok', service: 'payment_service' }.to_json]] }
end
