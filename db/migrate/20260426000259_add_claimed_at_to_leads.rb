class AddClaimedAtToLeads < ActiveRecord::Migration[8.0]
  def change
    add_column :leads, :claimed_at, :datetime
    add_index :leads, :claimed_at
  end
end
