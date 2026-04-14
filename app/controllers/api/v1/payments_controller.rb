module Api
  module V1
    class PaymentsController < ApplicationController
      before_action :set_payment, only: [:show, :refund]

      # GET /api/v1/payments
      def index
        payments = current_user_role == 'admin' ? Payment.all : Payment.where(customer_id: current_user_id)
        payments = payments.order(created_at: :desc)
        render json: { payments: payments.map { |p| serialize(p) }, total: payments.count }
      end

      # GET /api/v1/payments/:id
      def show
        unless current_user_role == 'admin' || @payment.customer_id == current_user_id
          return render_error('Forbidden', :forbidden)
        end

        render json: { payment: serialize(@payment) }
      end

      # GET /api/v1/payments/appointment/:appointment_id
      def by_appointment
        payment = Payment.find_by(appointment_id: params[:appointment_id])
        return render_error('Payment not found', :not_found) unless payment

        render json: { payment: serialize(payment) }
      end

      # POST /api/v1/payments
      def create
        result = StripeService.charge(
          amount:           payment_params[:amount].to_f,
          currency:         payment_params[:currency] || 'usd',
          payment_method_id: payment_params[:payment_method_id],
          customer_email:   current_user_email,
          appointment_id:   payment_params[:appointment_id]
        )

        if result[:success]
          payment = Payment.create!(
            appointment_id:    payment_params[:appointment_id],
            customer_id:       current_user_id,
            amount:            payment_params[:amount],
            currency:          payment_params[:currency] || 'USD',
            status:            'completed',
            payment_method:    payment_params[:payment_method_id],
            stripe_payment_id: result[:charge_id]
          )

          invoice = InvoiceService.create_for(payment)

          render json: {
            message: 'Payment successful',
            payment: serialize(payment),
            invoice_id: invoice.id
          }, status: :created
        else
          render_error("Payment failed: #{result[:error]}", :payment_required)
        end
      rescue Stripe::StripeError => e
        render_error("Stripe error: #{e.message}", :unprocessable_entity)
      end

      # POST /api/v1/payments/:id/refund
      def refund
        require_role('admin')
        return if performed?
        return render_error('Only completed payments can be refunded', :unprocessable_entity) unless @payment.completed?

        result = StripeService.refund(@payment.stripe_payment_id)

        if result[:success]
          @payment.update!(status: 'refunded')
          render json: { message: 'Refund processed', payment: serialize(@payment) }
        else
          render_error("Refund failed: #{result[:error]}", :unprocessable_entity)
        end
      rescue Stripe::StripeError => e
        render_error("Stripe error: #{e.message}", :unprocessable_entity)
      end

      private

      def set_payment
        @payment = Payment.find_by(id: params[:id])
        render_error('Payment not found', :not_found) unless @payment
      end

      def payment_params
        params.permit(:appointment_id, :amount, :currency, :payment_method_id)
      end

      def serialize(payment)
        {
          id: payment.id,
          appointment_id: payment.appointment_id,
          customer_id: payment.customer_id,
          amount: payment.amount.to_s,
          currency: payment.currency,
          status: payment.status,
          stripe_payment_id: payment.stripe_payment_id,
          created_at: payment.created_at
        }
      end
    end
  end
end
