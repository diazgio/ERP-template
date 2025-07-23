class CreateRoles < ActiveRecord::Migration[8.0]
  def change
    create_table :roles do |t|
      t.string :name, null: false
      t.string :role_type, null: false
      t.json :permissions, default: {}
      t.text :description
      t.boolean :is_default, default: false
      t.references :organization, null: true, foreign_key: true

      t.timestamps
    end
    
    add_index :roles, [:organization_id, :name], unique: true
    add_index :roles, :role_type
    add_index :roles, :is_default
  end
end
