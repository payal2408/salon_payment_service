class CreateInvoices < ActiveRecord::Migration[7.1]
  def change
    create_table :invoices do |t|
      t.references :payment,        null: false, foreign_key: true
      t.string     :invoice_number, null: false
      t.jsonb      :line_items,     null: false, default: []
      t.decimal    :subtotal,       precision: 10, scale: 2, null: false
      t.decimal    :tax,            precision: 10, scale: 2, null: false, default: 0
      t.decimal    :total,          precision: 10, scale: 2, null: false
      t.datetime   :issued_at

      t.timestamps
    end

    add_index :invoices, :invoice_number, unique: true
    add_index :invoices, :issued_at
  end
end
