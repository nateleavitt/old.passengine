class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :program_enrollment, null: false, foreign_key: true
      t.references :purchaser_user, null: false, foreign_key: { to_table: :users }
      t.integer :amount_cents
      t.string :currency, null: false, default: "USD"
      t.string :status, null: false, default: "pending"
      t.string :payment_type
      t.string :stripe_payment_intent_id
      t.string :stripe_invoice_id
      t.string :stripe_charge_id
      t.datetime :paid_at
      t.datetime :refunded_at

      t.timestamps
    end
  end
end
