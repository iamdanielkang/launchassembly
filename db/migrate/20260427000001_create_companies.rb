class CreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.string :name, null: false
      t.string :domain
      t.string :abn
      t.string :website
      t.text   :notes
      t.string :xero_contact_id

      t.timestamps
    end

    add_index :companies, :domain, unique: true
    add_index :companies, :xero_contact_id, unique: true
    add_index :companies, "lower(name)", name: "index_companies_on_lower_name"
  end
end
