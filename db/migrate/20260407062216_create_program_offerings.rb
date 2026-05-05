class CreateProgramOfferings < ActiveRecord::Migration[8.1]
  def change
    create_table :program_offerings do |t|
      t.references :program, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :billing_type
      t.integer :price_cents
      t.string :currency
      t.boolean :active, null: false, default: true
      t.string :stripe_product_id
      t.string :stripe_price_id

      t.timestamps
    end
  end
end
