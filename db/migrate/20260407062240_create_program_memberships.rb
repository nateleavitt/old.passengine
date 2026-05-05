class CreateProgramMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :program_memberships do |t|
      t.references :program_enrollment, null: false, foreign_key: true
      t.references :household_member, null: false, foreign_key: true
      t.string :status, null: false, default: "active"
      t.boolean :eligible, null: false, default: true
      t.string :ineligibility_reason
      t.datetime :starts_at
      t.datetime :ends_at

      t.timestamps
    end
  end
end
