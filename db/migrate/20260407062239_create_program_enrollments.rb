class CreateProgramEnrollments < ActiveRecord::Migration[8.1]
  def change
    create_table :program_enrollments do |t|
      t.references :program, null: false, foreign_key: true
      t.references :program_offering, null: false, foreign_key: true
      t.references :household, null: false, foreign_key: true
      t.references :purchaser_user, null: false, foreign_key: { to_table: :users }
      t.string :status, null: false, default: "pending"
      t.datetime :starts_at
      t.datetime :ends_at
      t.datetime :canceled_at
      t.string :stripe_customer_id
      t.string :stripe_subscription_id
      t.string :stripe_checkout_session_id
      t.boolean :auto_renew, null: false, default: false

      t.timestamps
    end
  end
end
