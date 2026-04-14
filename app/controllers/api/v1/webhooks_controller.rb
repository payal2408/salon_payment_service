module Api
  module V1
    # Handles incoming Stripe webhooks.
    # Authentication is done via Stripe-Signature header, NOT JWT.
    class WebhooksController < ActionController::API
      WEBHOOK_SECRET = ENV.fetch('STRIPE_WEBHOOK_SECRET', '')

      skip_before_action :verify_authenticity_token, raise: false

      def stripe
        payload    = request.body.read
        sig_header = request.env['HTTP_STRIPE_SIGNATURE']

        begin
          event = Stripe::Webhook.construct_event(payload, sig_header, WEBHOOK_SECRET)
        rescue JSON::ParserError
          return render json: { error: 'Invalid payload' }, status: :bad_request
        rescue Stripe::SignatureVerificationError
          return render json: { error: 'Invalid signature' }, status: :bad_request
        end

        case event['type']
        when 'payment_intent.succeeded'
          handle_payment_succeeded(event['data']['object'])
        when 'payment_intent.payment_failed'
          handle_payment_failed(event['data']['object'])
        when 'charge.refunded'
          handle_refunded(event['data']['object'])
        end

        render json: { received: true }
      end

      private

      def handle_payment_succeeded(payment_intent)
        payment = Payment.find_by(stripe_payment_id: payment_intent['id'])
        payment&.update(status: 'completed')
      end

      def handle_payment_failed(payment_intent)
        payment = Payment.find_by(stripe_payment_id: payment_intent['id'])
        payment&.update(status: 'failed')
      end

      def handle_refunded(charge)
        payment = Payment.find_by(stripe_payment_id: charge['payment_intent'])
        payment&.update(status: 'refunded')
      end
    end
  end
end
