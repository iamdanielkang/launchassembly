class AddXeroToInvoicesAndLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :invoices, :xero_invoice_id,         :string
    add_column :invoices, :xero_invoice_number,     :string
    add_column :invoices, :xero_online_invoice_url, :string
    add_index  :invoices, :xero_invoice_id, unique: true

    change_column_null :invoices, :stripe_invoice_id, true

    add_column :leads, :xero_contact_id, :string
    add_index  :leads, :xero_contact_id, unique: true
  end
end
