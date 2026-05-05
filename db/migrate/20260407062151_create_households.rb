class CreateHouseholds < ActiveRecord::Migration[8.1]
  def change
    create_table :households do |t|
      t.string :name
      t.references :owner_user, null: false, foreign_key: { to_table: :users }
      t.string :status, null: false, default: "active"

      t.timestamps
    end
  end
end
