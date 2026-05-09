class AddCrmFieldsToLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :leads, :status, :string, default: "new", null: false
    add_column :leads, :company_name, :string
    add_column :leads, :stripe_customer_id, :string
    add_column :leads, :portal_enabled, :boolean, default: false, null: false

    add_index :leads, :status
    add_index :leads, :stripe_customer_id, unique: true
  end
end
