class RemoveXeroContactIdFromContacts < ActiveRecord::Migration[8.1]
  def up
    if column_exists?(:contacts, :xero_contact_id)
      remove_index  :contacts, :xero_contact_id if index_exists?(:contacts, :xero_contact_id)
      remove_column :contacts, :xero_contact_id
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "xero_contact_id moved to companies. Restore from backup."
  end
end
