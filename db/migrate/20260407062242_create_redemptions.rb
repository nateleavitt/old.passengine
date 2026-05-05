class CreateRedemptions < ActiveRecord::Migration[8.1]
  def change
    create_table :redemptions do |t|
      t.references :pass, null: false, foreign_key: true
      t.references :program, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.references :household_member, null: false, foreign_key: true
      t.references :redeemed_by_user, null: false, foreign_key: { to_table: :users }
      t.datetime :redeemed_at, null: false
      t.string :status, null: false, default: "approved"
      t.string :denial_reason
      t.text :notes

      t.timestamps
    end
  end
end
