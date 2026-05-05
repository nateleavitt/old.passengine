class CreatePasses < ActiveRecord::Migration[8.1]
  def change
    create_table :passes do |t|
      t.references :program_membership, null: false, foreign_key: true
      t.references :program, null: false, foreign_key: true
      t.references :household_member, null: false, foreign_key: true
      t.string :pass_kind
      t.datetime :valid_from
      t.datetime :valid_until
      t.integer :redemption_limit
      t.integer :redemption_count
      t.string :status, null: false, default: "active"
      t.jsonb :metadata

      t.timestamps
    end
  end
end
