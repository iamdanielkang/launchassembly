class RenameLeadsToContacts < ActiveRecord::Migration[8.1]
  def up
    rename_table :leads, :contacts

    rename_column :notes,     :lead_id, :contact_id
    rename_column :proposals, :lead_id, :contact_id
    rename_column :invoices,  :lead_id, :contact_id
    rename_column :documents, :lead_id, :contact_id
    rename_column :users,     :lead_id, :contact_id
  end

  def down
    rename_column :users,     :contact_id, :lead_id
    rename_column :documents, :contact_id, :lead_id
    rename_column :invoices,  :contact_id, :lead_id
    rename_column :proposals, :contact_id, :lead_id
    rename_column :notes,     :contact_id, :lead_id

    rename_table :contacts, :leads
  end
end
