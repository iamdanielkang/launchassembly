class AddProposalAcceptanceAndAssociations < ActiveRecord::Migration[8.1]
  def change
    add_column :proposals, :accepted_at, :datetime
    add_column :proposals, :accepted_by, :string
    add_column :proposals, :accepted_ip, :string
    add_index  :proposals, :accepted_at

    add_reference :invoices,  :proposal, foreign_key: true, index: true
    add_reference :documents, :proposal, foreign_key: true, index: true

    add_column :documents, :document_type, :string, default: "generic", null: false
    add_index  :documents, :document_type
  end
end
