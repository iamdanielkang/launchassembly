class AddClaimTokenToLeads < ActiveRecord::Migration[8.0]
  disable_ddl_transaction!

  def up
    add_column :leads, :claim_token, :string
    add_index  :leads, :claim_token, unique: true

    Lead.reset_column_information
    Lead.where(claim_token: nil).find_each do |lead|
      loop do
        candidate = SecureRandom.alphanumeric(6)
        next if Lead.where(claim_token: candidate).exists?
        lead.update_columns(claim_token: candidate)
        break
      end
    end
  end

  def down
    remove_index  :leads, :claim_token
    remove_column :leads, :claim_token
  end
end
