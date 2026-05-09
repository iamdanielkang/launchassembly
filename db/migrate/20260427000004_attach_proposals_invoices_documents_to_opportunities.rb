class AttachProposalsInvoicesDocumentsToOpportunities < ActiveRecord::Migration[8.1]
  PERSONAL_EMAIL_DOMAINS = %w[
    gmail.com
    outlook.com
    icloud.com
    yahoo.com
    yahoo.com.au
    hotmail.com
    protonmail.com
    live.com
    me.com
    bigpond.com
  ].freeze

  def up
    ActiveRecord::Base.transaction do
      add_reference :proposals, :opportunity, foreign_key: true, index: true unless column_exists?(:proposals, :opportunity_id)
      add_reference :invoices,  :opportunity, foreign_key: true, index: true unless column_exists?(:invoices,  :opportunity_id)
      add_reference :documents, :opportunity, foreign_key: true, index: true unless column_exists?(:documents, :opportunity_id)

      backfill!

      change_column_null :proposals, :opportunity_id, false
      change_column_null :invoices,  :opportunity_id, false
      change_column_null :documents, :opportunity_id, false

      # We no longer scope invoices to proposals; an invoice is for the deal.
      remove_reference :invoices, :proposal if column_exists?(:invoices, :proposal_id)

      # Documents now sit on opportunities, not proposals.
      remove_reference :documents, :proposal if column_exists?(:documents, :proposal_id)

      # Children's contact_id stays: portal scopes invoices/documents/proposals
      # by contact for access control.

      # Old per-contact statuses live on opportunities now; archived_at on contact
      # holds the one contact-level lifecycle bit we still care about.
      if column_exists?(:contacts, :status)
        remove_index  :contacts, :status if index_exists?(:contacts, :status)
        remove_column :contacts, :status
      end

      # company_name moved to the companies table.
      remove_column :contacts, :company_name if column_exists?(:contacts, :company_name)
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Backfill drops contacts.company_name and contacts.status. Restore from backup."
  end

  private

  # All steps are guarded so the migration can be safely rerun if it bails
  # halfway through. Wrapped in the outer up-transaction; on any raise the
  # whole thing rolls back.
  def backfill!
    conn = ActiveRecord::Base.connection

    # 1. Companies from existing contacts.company_name (where present).
    if column_exists?(:contacts, :company_name)
      conn.execute(<<~SQL)
        INSERT INTO companies (name, created_at, updated_at)
        SELECT DISTINCT TRIM(c.company_name), NOW(), NOW()
        FROM contacts c
        WHERE c.company_name IS NOT NULL
          AND TRIM(c.company_name) <> ''
          AND NOT EXISTS (
            SELECT 1 FROM companies co WHERE LOWER(co.name) = LOWER(TRIM(c.company_name))
          )
      SQL

      # Attach contacts to those companies by name.
      conn.execute(<<~SQL)
        UPDATE contacts c
        SET company_id = co.id
        FROM companies co
        WHERE c.company_id IS NULL
          AND c.company_name IS NOT NULL
          AND LOWER(TRIM(c.company_name)) = LOWER(co.name)
      SQL
    end

    # 2. Derive companies from email domain for contacts still without one.
    #    Personal-email domains (gmail/etc) are skipped here; they fall through
    #    to step 3.
    personal_list = PERSONAL_EMAIL_DOMAINS.map { |d| conn.quote(d) }.join(",")
    conn.execute(<<~SQL)
      INSERT INTO companies (name, domain, created_at, updated_at)
      SELECT DISTINCT
        INITCAP(REPLACE(SPLIT_PART(LOWER(SPLIT_PART(c.email, '@', 2)), '.', 1), '-', ' ')),
        LOWER(SPLIT_PART(c.email, '@', 2)),
        NOW(), NOW()
      FROM contacts c
      WHERE c.company_id IS NULL
        AND c.email IS NOT NULL
        AND POSITION('@' IN c.email) > 0
        AND LOWER(SPLIT_PART(c.email, '@', 2)) NOT IN (#{personal_list})
      ON CONFLICT (domain) DO NOTHING
    SQL

    conn.execute(<<~SQL)
      UPDATE contacts c
      SET company_id = co.id
      FROM companies co
      WHERE c.company_id IS NULL
        AND c.email IS NOT NULL
        AND co.domain = LOWER(SPLIT_PART(c.email, '@', 2))
    SQL

    # 3. Personal-email contacts (no company yet): derive a company from the
    #    contact's own name. Same-name contacts collapse onto one company —
    #    edge case, acceptable.
    conn.execute(<<~SQL)
      INSERT INTO companies (name, created_at, updated_at)
      SELECT DISTINCT TRIM(c.name), NOW(), NOW()
      FROM contacts c
      WHERE c.company_id IS NULL
        AND c.name IS NOT NULL
        AND TRIM(c.name) <> ''
        AND NOT EXISTS (
          SELECT 1 FROM companies co WHERE LOWER(co.name) = LOWER(TRIM(c.name))
        )
    SQL

    conn.execute(<<~SQL)
      UPDATE contacts c
      SET company_id = co.id
      FROM companies co
      WHERE c.company_id IS NULL
        AND c.name IS NOT NULL
        AND LOWER(TRIM(c.name)) = LOWER(co.name)
    SQL

    # 4. Translate archived contacts to archived_at (idempotent).
    if column_exists?(:contacts, :status)
      conn.execute(<<~SQL)
        UPDATE contacts
        SET archived_at = updated_at
        WHERE status = 'archived' AND archived_at IS NULL
      SQL
    end

    # 5. Pick contacts who need an opportunity:
    #    - status in (contacted, proposal_sent, closed_won, closed_lost), OR
    #    - has any proposal / invoice / document attached
    #    - NEVER for archived (even if children) — confirmed zero archived
    #      contacts in prod have any children, so no orphans result.
    #    - NEVER for contacts that already have an opportunity (idempotent).
    status_filter = if column_exists?(:contacts, :status)
                      "COALESCE(c.status, '') <> 'archived' AND ("\
                      "c.status IN ('contacted','proposal_sent','closed_won','closed_lost') OR "\
                      "EXISTS (SELECT 1 FROM proposals p WHERE p.contact_id = c.id) OR "\
                      "EXISTS (SELECT 1 FROM invoices  i WHERE i.contact_id = c.id) OR "\
                      "EXISTS (SELECT 1 FROM documents d WHERE d.contact_id = c.id))"
                    else
                      # If status is already gone, don't re-create opps; the
                      # backfill must have run before.
                      "FALSE"
                    end

    contacts_needing_opp = conn.exec_query(<<~SQL).rows.flatten
      SELECT c.id
      FROM contacts c
      WHERE #{status_filter}
        AND NOT EXISTS (SELECT 1 FROM opportunities o WHERE o.contact_id = c.id)
    SQL

    contacts_needing_opp.each do |contact_id|
      row = conn.exec_query(<<~SQL).first
        SELECT c.status, c.company_id, c.name AS contact_name, c.updated_at,
               co.name AS company_name
        FROM contacts c
        LEFT JOIN companies co ON co.id = c.company_id
        WHERE c.id = #{contact_id}
      SQL
      stage, won_at, lost_at = stage_for(row["status"])
      ts = conn.quote(row["updated_at"])

      opp_name = row["company_name"].present? ?
                   "#{row["company_name"]} - #{row["contact_name"]}" :
                   row["contact_name"].to_s

      conn.execute(<<~SQL)
        INSERT INTO opportunities (contact_id, company_id, name, stage, won_at, lost_at, created_at, updated_at)
        VALUES (
          #{contact_id},
          #{row["company_id"] || 'NULL'},
          #{conn.quote(opp_name)},
          #{conn.quote(stage)},
          #{won_at ? ts : 'NULL'},
          #{lost_at ? ts : 'NULL'},
          #{ts},
          #{ts}
        )
      SQL
    end

    # 6. Attach proposals/invoices/documents to their contact's opportunity.
    %w[proposals invoices documents].each do |table|
      conn.execute(<<~SQL)
        UPDATE #{table} t
        SET opportunity_id = o.id
        FROM opportunities o
        WHERE t.opportunity_id IS NULL
          AND o.contact_id = t.contact_id
      SQL
    end

    # 7. Final sanity check — error out if anything is unattached.
    %w[proposals invoices documents].each do |table|
      orphans = conn.exec_query("SELECT COUNT(*) AS c FROM #{table} WHERE opportunity_id IS NULL").first["c"].to_i
      raise "Backfill left #{orphans} orphan rows in #{table}" if orphans.positive?
    end
  end

  def stage_for(old_status)
    case old_status
    when "proposal_sent" then [ "proposal_sent", false, false ]
    when "closed_won"    then [ "won",           true,  false ]
    when "closed_lost"   then [ "lost",          false, true  ]
    when "contacted"     then [ "contacted",     false, false ]
    else                      [ "new",           false, false ]
    end
  end
end
