class CreateUserLocations < ActiveRecord::Migration[8.0]
  def change
    create_table :user_locations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.string :role, null: false
      t.datetime :assigned_at, null: false

      t.timestamps
    end
    
    add_index :user_locations, [:user_id, :location_id], unique: true
    add_index :user_locations, :role
    add_index :user_locations, :assigned_at
  end
end
