class AddRequiresSignatureToDocuments < ActiveRecord::Migration[8.1]
  def change
    add_column :documents, :requires_signature, :boolean, default: true, null: false
  end
end
