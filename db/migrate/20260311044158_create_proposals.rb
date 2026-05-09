class CreateProposals < ActiveRecord::Migration[8.1]
  def change
    create_table :proposals do |t|
      t.references :lead, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false, default: ""
      t.string :status, null: false, default: "draft"
      t.datetime :shared_at

      t.timestamps
    end

    add_index :proposals, :status
  end
end
