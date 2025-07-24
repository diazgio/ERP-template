class CreateLocations < ActiveRecord::Migration[8.0]
  def change
    create_table :locations do |t|
      t.string :name, null: false
      t.text :address
      t.string :city, null: false
      t.string :state
      t.string :country, null: false
      t.string :postal_code
      t.string :phone, null: false
      t.string :email
      t.integer :status, default: 0
      t.references :organization, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :locations, [:organization_id, :name], unique: true
    add_index :locations, :status
  end
end
