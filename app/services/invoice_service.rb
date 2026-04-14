class InvoiceService
  TAX_RATE = 0.08  # 8%

  def self.create_for(payment)
    subtotal = payment.amount
    tax      = (subtotal * TAX_RATE).round(2)
    total    = subtotal + tax

    Invoice.create!(
      payment_id: payment.id,
      line_items: [
        { description: "Salon appointment ##{payment.appointment_id}", amount: subtotal.to_s }
      ],
      subtotal:  subtotal,
      tax:       tax,
      total:     total,
      issued_at: Time.current
    )
  end
end
