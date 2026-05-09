class CreateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :documents do |t|
      t.references :lead, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false, default: ""
      t.string :status, null: false, default: "draft"
      t.string :signee_name
      t.datetime :signed_at
      t.string :signed_ip
      t.datetime :shared_at
      t.timestamps
    end

    add_index :documents, :status
  end
end
