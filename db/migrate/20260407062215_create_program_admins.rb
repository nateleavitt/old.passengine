class CreateProgramAdmins < ActiveRecord::Migration[8.1]
  def change
    create_table :program_admins do |t|
      t.references :program, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
