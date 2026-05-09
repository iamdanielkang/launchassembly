class AddPortalTokenToLeads < ActiveRecord::Migration[8.0]
  def change
    add_column :leads, :portal_token, :string
    add_index :leads, :portal_token, unique: true
  end
end
