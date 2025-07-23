class CreateOrganizations < ActiveRecord::Migration[8.0]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :domain, null: false
      t.string :subdomain
      t.integer :status, default: 0
      t.json :settings, default: {}
      t.text :description
      t.string :industry
      t.string :time_zone, default: 'UTC'

      t.timestamps
    end
    
    add_index :organizations, :domain, unique: true
    add_index :organizations, :subdomain, unique: true
    add_index :organizations, :status
  end
end
