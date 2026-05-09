class AddSourceToLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :leads, :source, :string, default: "home"
    add_index :leads, :source
  end
end
