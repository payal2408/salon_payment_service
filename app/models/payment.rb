class Payment < ApplicationRecord
  STATUSES = %w[pending completed failed refunded].freeze

  belongs_to :invoice, optional: true

  validates :appointment_id, presence: true
  validates :customer_id,    presence: true
  validates :amount,         presence: true, numericality: { greater_than: 0 }
  validates :currency,       presence: true, length: { is: 3 }
  validates :status,         inclusion: { in: STATUSES }

  scope :by_status,      ->(s) { where(status: s) }
  scope :for_customer,   ->(id) { where(customer_id: id) }

  STATUSES.each do |s|
    define_method("#{s}?") { status == s }
  end
end
