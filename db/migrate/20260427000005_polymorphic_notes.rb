class PolymorphicNotes < ActiveRecord::Migration[8.1]
  def up
    ActiveRecord::Base.transaction do
      add_reference :notes, :company,     foreign_key: true, index: true unless column_exists?(:notes, :company_id)
      add_reference :notes, :opportunity, foreign_key: true, index: true unless column_exists?(:notes, :opportunity_id)

      change_column_null :notes, :contact_id, true

      execute "ALTER TABLE notes DROP CONSTRAINT IF EXISTS notes_attachable_present"
      execute <<~SQL
        ALTER TABLE notes
        ADD CONSTRAINT notes_attachable_present
        CHECK (contact_id IS NOT NULL OR company_id IS NOT NULL OR opportunity_id IS NOT NULL)
      SQL

      # The legacy free-form `companies.notes` text column is replaced by
      # the polymorphic Note model. Confirmed empty in prod before drop.
      remove_column :companies, :notes if column_exists?(:companies, :notes)
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Drops companies.notes text. Restore from backup."
  end
end
