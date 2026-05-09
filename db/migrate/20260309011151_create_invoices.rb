class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :lead, null: false, foreign_key: true
      t.string :stripe_invoice_id, null: false
      t.string :stripe_hosted_invoice_url
      t.string :stripe_invoice_pdf_url
      t.string :description, null: false
      t.integer :amount_cents, null: false
      t.string :currency, default: "aud", null: false
      t.string :status, default: "draft", null: false
      t.datetime :paid_at

      t.timestamps
    end

    add_index :invoices, :stripe_invoice_id, unique: true
    add_index :invoices, :status
  end
end
