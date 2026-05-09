class MovePortalToCompanies < ActiveRecord::Migration[8.1]
  def up
    ActiveRecord::Base.transaction do
      add_column :companies, :portal_token,   :string                              unless column_exists?(:companies, :portal_token)
      add_column :companies, :portal_enabled, :boolean, default: false, null: false unless column_exists?(:companies, :portal_enabled)
      add_index  :companies, :portal_token, unique: true                            unless index_exists?(:companies, :portal_token)

      # Copy each portal-enabled contact's token onto its company. If multiple
      # portal-enabled contacts share a company, the lowest contact id wins
      # (audit confirmed zero collisions in current prod). Companies that
      # already have a portal_token are skipped — idempotent.
      if column_exists?(:contacts, :portal_token) && column_exists?(:contacts, :portal_enabled)
        execute(<<~SQL)
          UPDATE companies co
          SET portal_token   = sub.portal_token,
              portal_enabled = TRUE
          FROM (
            SELECT DISTINCT ON (c.company_id) c.company_id, c.portal_token
            FROM contacts c
            WHERE c.portal_enabled = TRUE
              AND c.company_id    IS NOT NULL
              AND c.portal_token  IS NOT NULL
            ORDER BY c.company_id, c.id
          ) sub
          WHERE co.id = sub.company_id
            AND co.portal_token IS NULL
        SQL

        remove_index  :contacts, :portal_token if index_exists?(:contacts, :portal_token)
        remove_column :contacts, :portal_token
        remove_column :contacts, :portal_enabled
      end
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Drops contacts.portal_token / portal_enabled. Restore from backup."
  end
end
