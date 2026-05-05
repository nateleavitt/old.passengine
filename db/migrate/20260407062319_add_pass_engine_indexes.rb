class AddPassEngineIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :stripe_customer_id
    add_index :program_admins, %i[program_id user_id], unique: true
    add_index :location_staffs, %i[location_id user_id], unique: true
    add_index :program_locations, %i[program_id location_id], unique: true
    add_index :program_enrollments, :stripe_subscription_id
    add_index :program_enrollments, :stripe_checkout_session_id
    add_index :passes, %i[program_id status]
    add_index :passes, %i[valid_from valid_until]
    add_index :redemptions, %i[location_id redeemed_at]
    add_index :payments, :stripe_payment_intent_id
    add_index :payments, :stripe_invoice_id
  end
end
