class CreateLocationStaffs < ActiveRecord::Migration[8.1]
  def change
    create_table :location_staffs do |t|
      t.references :location, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
