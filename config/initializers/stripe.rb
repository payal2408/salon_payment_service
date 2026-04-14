Stripe.api_key = ENV.fetch('STRIPE_SECRET_KEY') { raise 'STRIPE_SECRET_KEY not set!' if Rails.env.production? }
