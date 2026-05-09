class CreateLeads < ActiveRecord::Migration[8.0]
  def change
    create_table :leads do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.text :project_description, null: false

      t.timestamps
    end

    add_index :leads, :email
    add_index :leads, :created_at
  end
end

