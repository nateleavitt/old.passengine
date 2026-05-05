# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_07_180000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "household_members", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "first_name"
    t.string "gender"
    t.bigint "household_id", null: false
    t.string "last_name"
    t.string "role"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["household_id"], name: "index_household_members_on_household_id"
    t.index ["user_id"], name: "index_household_members_on_user_id"
  end

  create_table "households", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.bigint "owner_user_id", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_user_id"], name: "index_households_on_owner_user_id"
  end

  create_table "location_staffs", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.bigint "location_id", null: false
    t.string "role"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["location_id", "user_id"], name: "index_location_staffs_on_location_id_and_user_id", unique: true
    t.index ["location_id"], name: "index_location_staffs_on_location_id"
    t.index ["user_id"], name: "index_location_staffs_on_user_id"
  end

  create_table "locations", force: :cascade do |t|
    t.string "address_line_1"
    t.string "address_line_2"
    t.string "city"
    t.string "country"
    t.datetime "created_at", null: false
    t.string "email"
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.string "name"
    t.string "phone"
    t.string "postal_code"
    t.string "state"
    t.string "status"
    t.datetime "updated_at", null: false
  end

  create_table "passes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "household_member_id", null: false
    t.jsonb "metadata"
    t.string "pass_kind"
    t.bigint "program_id", null: false
    t.bigint "program_membership_id", null: false
    t.string "public_code"
    t.integer "redemption_count"
    t.integer "redemption_limit"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.datetime "valid_from"
    t.datetime "valid_until"
    t.index ["household_member_id"], name: "index_passes_on_household_member_id"
    t.index ["program_id", "status"], name: "index_passes_on_program_id_and_status"
    t.index ["program_id"], name: "index_passes_on_program_id"
    t.index ["program_membership_id"], name: "index_passes_on_program_membership_id"
    t.index ["public_code"], name: "index_passes_on_public_code", unique: true
    t.index ["valid_from", "valid_until"], name: "index_passes_on_valid_from_and_valid_until"
  end

  create_table "payments", force: :cascade do |t|
    t.integer "amount_cents"
    t.datetime "created_at", null: false
    t.string "currency", default: "USD", null: false
    t.datetime "paid_at"
    t.string "payment_type"
    t.bigint "program_enrollment_id", null: false
    t.bigint "purchaser_user_id", null: false
    t.datetime "refunded_at"
    t.string "status", default: "pending", null: false
    t.string "stripe_charge_id"
    t.string "stripe_invoice_id"
    t.string "stripe_payment_intent_id"
    t.datetime "updated_at", null: false
    t.index ["program_enrollment_id"], name: "index_payments_on_program_enrollment_id"
    t.index ["purchaser_user_id"], name: "index_payments_on_purchaser_user_id"
    t.index ["stripe_invoice_id"], name: "index_payments_on_stripe_invoice_id"
    t.index ["stripe_payment_intent_id"], name: "index_payments_on_stripe_payment_intent_id"
  end

  create_table "program_admins", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.bigint "program_id", null: false
    t.string "role"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["program_id", "user_id"], name: "index_program_admins_on_program_id_and_user_id", unique: true
    t.index ["program_id"], name: "index_program_admins_on_program_id"
    t.index ["user_id"], name: "index_program_admins_on_user_id"
  end

  create_table "program_enrollments", force: :cascade do |t|
    t.boolean "auto_renew", default: false, null: false
    t.datetime "canceled_at"
    t.datetime "created_at", null: false
    t.datetime "ends_at"
    t.bigint "household_id", null: false
    t.bigint "program_id", null: false
    t.bigint "program_offering_id", null: false
    t.bigint "purchaser_user_id", null: false
    t.datetime "starts_at"
    t.string "status", default: "pending", null: false
    t.string "stripe_checkout_session_id"
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.datetime "updated_at", null: false
    t.index ["household_id"], name: "index_program_enrollments_on_household_id"
    t.index ["program_id"], name: "index_program_enrollments_on_program_id"
    t.index ["program_offering_id"], name: "index_program_enrollments_on_program_offering_id"
    t.index ["purchaser_user_id"], name: "index_program_enrollments_on_purchaser_user_id"
    t.index ["stripe_checkout_session_id"], name: "index_program_enrollments_on_stripe_checkout_session_id"
    t.index ["stripe_subscription_id"], name: "index_program_enrollments_on_stripe_subscription_id"
  end

  create_table "program_locations", force: :cascade do |t|
    t.string "age_rule_type"
    t.datetime "created_at", null: false
    t.text "eligibility_notes"
    t.datetime "joined_at"
    t.bigint "location_id", null: false
    t.integer "max_age"
    t.integer "min_age"
    t.bigint "program_id", null: false
    t.text "redemption_instructions"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["location_id"], name: "index_program_locations_on_location_id"
    t.index ["program_id", "location_id"], name: "index_program_locations_on_program_id_and_location_id", unique: true
    t.index ["program_id"], name: "index_program_locations_on_program_id"
  end

  create_table "program_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "eligible", default: true, null: false
    t.datetime "ends_at"
    t.bigint "household_member_id", null: false
    t.string "ineligibility_reason"
    t.bigint "program_enrollment_id", null: false
    t.datetime "starts_at"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.index ["household_member_id"], name: "index_program_memberships_on_household_member_id"
    t.index ["program_enrollment_id"], name: "index_program_memberships_on_program_enrollment_id"
  end

  create_table "program_offerings", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "billing_type"
    t.datetime "created_at", null: false
    t.string "currency"
    t.text "description"
    t.string "name"
    t.integer "price_cents"
    t.bigint "program_id", null: false
    t.string "stripe_price_id"
    t.string "stripe_product_id"
    t.datetime "updated_at", null: false
    t.index ["program_id"], name: "index_program_offerings_on_program_id"
  end

  create_table "programs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.string "status", default: "draft", null: false
    t.string "subdomain"
    t.string "support_email"
    t.string "support_phone"
    t.string "timezone"
    t.datetime "updated_at", null: false
    t.index ["subdomain"], name: "index_programs_on_subdomain", unique: true
  end

  create_table "redemptions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "denial_reason"
    t.bigint "household_member_id", null: false
    t.bigint "location_id", null: false
    t.text "notes"
    t.bigint "pass_id", null: false
    t.bigint "program_id", null: false
    t.datetime "redeemed_at", null: false
    t.bigint "redeemed_by_user_id", null: false
    t.string "status", default: "approved", null: false
    t.datetime "updated_at", null: false
    t.index ["household_member_id"], name: "index_redemptions_on_household_member_id"
    t.index ["location_id", "redeemed_at"], name: "index_redemptions_on_location_id_and_redeemed_at"
    t.index ["location_id"], name: "index_redemptions_on_location_id"
    t.index ["pass_id"], name: "index_redemptions_on_pass_id"
    t.index ["program_id"], name: "index_redemptions_on_program_id"
    t.index ["redeemed_by_user_id"], name: "index_redemptions_on_redeemed_by_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "first_name"
    t.datetime "last_login_at"
    t.string "last_name"
    t.string "password_digest"
    t.string "phone"
    t.string "status", default: "active", null: false
    t.string "stripe_customer_id"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["stripe_customer_id"], name: "index_users_on_stripe_customer_id"
  end

  add_foreign_key "household_members", "households"
  add_foreign_key "household_members", "users"
  add_foreign_key "households", "users", column: "owner_user_id"
  add_foreign_key "location_staffs", "locations"
  add_foreign_key "location_staffs", "users"
  add_foreign_key "passes", "household_members"
  add_foreign_key "passes", "program_memberships"
  add_foreign_key "passes", "programs"
  add_foreign_key "payments", "program_enrollments"
  add_foreign_key "payments", "users", column: "purchaser_user_id"
  add_foreign_key "program_admins", "programs"
  add_foreign_key "program_admins", "users"
  add_foreign_key "program_enrollments", "households"
  add_foreign_key "program_enrollments", "program_offerings"
  add_foreign_key "program_enrollments", "programs"
  add_foreign_key "program_enrollments", "users", column: "purchaser_user_id"
  add_foreign_key "program_locations", "locations"
  add_foreign_key "program_locations", "programs"
  add_foreign_key "program_memberships", "household_members"
  add_foreign_key "program_memberships", "program_enrollments"
  add_foreign_key "program_offerings", "programs"
  add_foreign_key "redemptions", "household_members"
  add_foreign_key "redemptions", "locations"
  add_foreign_key "redemptions", "passes"
  add_foreign_key "redemptions", "programs"
  add_foreign_key "redemptions", "users", column: "redeemed_by_user_id"
end
