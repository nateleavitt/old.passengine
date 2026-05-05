class CreatePrograms < ActiveRecord::Migration[8.1]
  def change
    create_table :programs do |t|
      t.string :name
      t.string :subdomain
      t.text :description
      t.string :status, null: false, default: "draft"
      t.string :support_email
      t.string :support_phone
      t.string :timezone

      t.timestamps
    end
    add_index :programs, :subdomain, unique: true
  end
end
