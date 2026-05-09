class CreateXeroConnections < ActiveRecord::Migration[8.1]
  def change
    create_table :xero_connections do |t|
      t.text     :access_token
      t.text     :refresh_token
      t.datetime :expires_at
      t.string   :tenant_id
      t.string   :tenant_name

      t.timestamps
    end
  end
end
