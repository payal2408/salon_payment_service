class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.bigint  :appointment_id,    null: false
      t.bigint  :customer_id,       null: false
      t.decimal :amount,            precision: 10, scale: 2, null: false
      t.string  :currency,          null: false, default: 'USD', limit: 3
      t.string  :status,            null: false, default: 'pending'
      t.string  :payment_method
      t.string  :stripe_payment_id

      t.timestamps
    end

    add_index :payments, :appointment_id, unique: true
    add_index :payments, :customer_id
    add_index :payments, :status
    add_index :payments, :stripe_payment_id
  end
end
