class CreateHouseholdMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :household_members do |t|
      t.references :household, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.string :first_name
      t.string :last_name
      t.string :role
      t.date :date_of_birth
      t.string :gender
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
