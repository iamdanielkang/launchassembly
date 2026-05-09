class MigrateLeadStatuses < ActiveRecord::Migration[7.1]
  def up
    # Map old statuses to new CRM statuses
    execute "UPDATE leads SET status = 'proposal_sent' WHERE status = 'quoted'"
    execute "UPDATE leads SET status = 'closed_won' WHERE status IN ('active', 'completed')"
  end

  def down
    # Not reversible since we can't distinguish active vs completed
    execute "UPDATE leads SET status = 'quoted' WHERE status = 'proposal_sent'"
    execute "UPDATE leads SET status = 'active' WHERE status = 'closed_won'"
  end
end
