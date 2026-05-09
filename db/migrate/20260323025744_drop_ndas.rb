class DropNdas < ActiveRecord::Migration[8.1]
  def up
    drop_table :ndas
  end

  def down
    create_table :ndas do |t|
      t.references :lead, null: false, foreign_key: true
      t.string :status, default: "pending"
      t.string :signee_name
      t.datetime :signed_at
      t.string :signed_ip
      t.text :template_snapshot, null: false
      t.timestamps
    end
    add_index :ndas, :status
  end
end
