class AddLeadScoreToLeads < ActiveRecord::Migration[7.1]
  def change
    add_column :leads, :lead_score, :integer
  end
end
