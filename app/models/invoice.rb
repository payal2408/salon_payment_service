class Invoice < ApplicationRecord
  belongs_to :payment

  validates :invoice_number, presence: true, uniqueness: true
  validates :total,          presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_invoice_number, on: :create

  private

  def set_invoice_number
    self.invoice_number ||= "INV-#{Time.current.strftime('%Y%m%d')}-#{SecureRandom.hex(4).upcase}"
  end
end
