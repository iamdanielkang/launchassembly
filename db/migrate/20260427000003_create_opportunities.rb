class CreateOpportunities < ActiveRecord::Migration[8.1]
  def change
    create_table :opportunities do |t|
      t.references :contact, foreign_key: true, index: true
      t.references :company, foreign_key: true, index: true
      t.string     :name, null: false
      t.string     :stage, null: false, default: "new"
      t.bigint     :estimated_value_cents
      t.date       :close_date_estimate
      t.datetime   :won_at
      t.datetime   :lost_at
      t.text       :lost_reason

      t.timestamps
    end

    add_index :opportunities, :stage
    add_index :opportunities, :won_at
    add_index :opportunities, :lost_at

    # At least one owner: contact or company.
    reversible do |dir|
      dir.up do
        execute <<~SQL
          ALTER TABLE opportunities
          ADD CONSTRAINT opportunities_owner_present
          CHECK (contact_id IS NOT NULL OR company_id IS NOT NULL)
        SQL
      end
      dir.down do
        execute "ALTER TABLE opportunities DROP CONSTRAINT IF EXISTS opportunities_owner_present"
      end
    end
  end
end
