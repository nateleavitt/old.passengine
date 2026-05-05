class CreateProgramLocations < ActiveRecord::Migration[8.1]
  def change
    create_table :program_locations do |t|
      t.references :program, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.string :status
      t.integer :min_age
      t.integer :max_age
      t.string :age_rule_type
      t.text :eligibility_notes
      t.datetime :joined_at
      t.text :redemption_instructions

      t.timestamps
    end
  end
end
