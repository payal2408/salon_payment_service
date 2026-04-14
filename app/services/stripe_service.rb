class StripeService
  # Charges a customer via Stripe PaymentIntents.
  # Returns { success: true, charge_id: ... } or { success: false, error: ... }
  def self.charge(amount:, currency:, payment_method_id:, customer_email:, appointment_id:)
    # Convert to cents (Stripe expects integer cents)
    amount_cents = (amount * 100).to_i

    intent = Stripe::PaymentIntent.create({
      amount:               amount_cents,
      currency:             currency.downcase,
      payment_method:       payment_method_id,
      confirm:              true,
      return_url:           'https://yourdomain.com/payments/complete',
      receipt_email:        customer_email,
      metadata:             { appointment_id: appointment_id },
      automatic_payment_methods: { enabled: true, allow_redirects: 'never' }
    })

    { success: true, charge_id: intent.id }
  rescue Stripe::CardError => e
    { success: false, error: e.message }
  rescue Stripe::StripeError => e
    { success: false, error: e.message }
  end

  # Issues a full refund for a given PaymentIntent ID.
  def self.refund(payment_intent_id)
    refund = Stripe::Refund.create({ payment_intent: payment_intent_id })
    { success: true, refund_id: refund.id }
  rescue Stripe::StripeError => e
    { success: false, error: e.message }
  end
end
