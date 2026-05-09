class AddCompanyAndArchivedAtToContacts < ActiveRecord::Migration[8.1]
  def change
    add_reference :contacts, :company, foreign_key: true, index: true
    add_column    :contacts, :archived_at, :datetime
    add_index     :contacts, :archived_at
  end
end
