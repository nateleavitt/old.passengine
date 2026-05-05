# PassEngine sample data — run `bin/rails db:seed` after `db:migrate`.
# Password for all sample users: `password`

admin = User.find_or_initialize_by(email: "admin@passengine.test")
admin.assign_attributes(
  first_name: "Alex",
  last_name: "Admin",
  phone: "555-0100",
  password: "password",
  password_confirmation: "password",
  status: :active
)
admin.save!

staff_user = User.find_or_initialize_by(email: "staff@passengine.test")
staff_user.assign_attributes(
  first_name: "Sam",
  last_name: "Staff",
  phone: "555-0101",
  password: "password",
  password_confirmation: "password",
  status: :active
)
staff_user.save!

owner_staff = User.find_or_initialize_by(email: "owner@passengine.test")
owner_staff.assign_attributes(
  first_name: "Olivia",
  last_name: "Owner",
  phone: "555-0103",
  password: "password",
  password_confirmation: "password",
  status: :active
)
owner_staff.save!

family = User.find_or_initialize_by(email: "family@passengine.test")
family.assign_attributes(
  first_name: "Jamie",
  last_name: "Purchaser",
  phone: "555-0102",
  password: "password",
  password_confirmation: "password",
  status: :active,
  stripe_customer_id: "cus_seed_family"
)
family.save!

program = Program.find_or_initialize_by(subdomain: "kidsskatefree")
program.assign_attributes(
  name: "Kids Skate Free",
  description: "Sample skating membership program.",
  status: :active,
  support_email: "support@kidsskatefree.test",
  support_phone: "555-0110",
  timezone: "America/Chicago"
)
program.save!

ProgramAdmin.find_or_create_by!(program: program, user: admin) do |pa|
  pa.role = :owner
  pa.active = true
end

offering = ProgramOffering.find_or_initialize_by(program: program, name: "Monthly Family Membership")
offering.assign_attributes(
  description: "Unlimited family enrollments under one subscription (demo).",
  billing_type: :monthly,
  price_cents: 1299,
  currency: "USD",
  active: true,
  stripe_product_id: "prod_seed_ksf",
  stripe_price_id: "price_seed_ksf_monthly"
)
offering.save!

rink = Location.find_or_initialize_by(name: "Riverside Ice Arena")
rink.assign_attributes(
  address_line_1: "100 Ice House Rd",
  city: "Chicago",
  state: "IL",
  postal_code: "60601",
  country: "US",
  phone: "555-0200",
  email: "rink@example.test",
  status: :active
)
rink.save!

mall_rink = Location.find_or_initialize_by(name: "Mall Inline Center")
mall_rink.assign_attributes(
  address_line_1: "200 Mall Way",
  city: "Chicago",
  state: "IL",
  postal_code: "60602",
  country: "US",
  status: :active
)
mall_rink.save!

pl_rink = ProgramLocation.find_or_initialize_by(program: program, location: rink)
pl_rink.assign_attributes(
  status: :active,
  min_age: nil,
  max_age: 12,
  age_rule_type: :at_redemption,
  eligibility_notes: "Must be 12 or under at time of visit.",
  joined_at: Time.current,
  redemption_instructions: "Check in at the front desk with pass code."
)
pl_rink.save!

pl_mall = ProgramLocation.find_or_initialize_by(program: program, location: mall_rink)
pl_mall.assign_attributes(
  status: :active,
  max_age: 10,
  age_rule_type: :at_redemption,
  joined_at: Time.current
)
pl_mall.save!

LocationStaff.find_or_create_by!(location: rink, user: staff_user) do |ls|
  ls.role = :staff
  ls.active = true
end

LocationStaff.find_or_create_by!(location: rink, user: owner_staff) do |ls|
  ls.role = :owner
  ls.active = true
end

household = Household.find_or_initialize_by(name: "Leavitt Family", owner_user: family)
household.status = :active
household.save!

child_one = HouseholdMember.find_or_initialize_by(household: household, first_name: "Taylor", last_name: "Leavitt")
child_one.assign_attributes(
  role: :child,
  date_of_birth: 10.years.ago.to_date,
  active: true
)
child_one.save!

child_two = HouseholdMember.find_or_initialize_by(household: household, first_name: "Jordan", last_name: "Leavitt")
child_two.assign_attributes(
  role: :child,
  date_of_birth: 8.years.ago.to_date,
  active: true
)
child_two.save!

enrollment = ProgramEnrollment.find_or_initialize_by(
  program: program,
  household: household,
  purchaser_user: family
)
enrollment.assign_attributes(
  program_offering: offering,
  status: :active,
  starts_at: Time.current.beginning_of_month,
  ends_at: Time.current.end_of_month.end_of_day,
  stripe_customer_id: family.stripe_customer_id,
  stripe_subscription_id: "sub_seed_ksf",
  stripe_checkout_session_id: "cs_seed_completed",
  auto_renew: true
)
enrollment.save!

# Mirror paid Stripe activity: the purchaser is the household owner (`family`), not child members.
# Passes attach to kids via program_memberships; payments attach to the enrollment + purchaser_user.
Payment.find_or_create_by!(program_enrollment: enrollment, stripe_payment_intent_id: "pi_seed_ksf_checkout") do |pay|
  pay.purchaser_user = family
  pay.amount_cents = offering.price_cents
  pay.currency = offering.currency
  pay.status = :paid
  pay.payment_type = :checkout
  pay.stripe_charge_id = "ch_seed_ksf_checkout"
  pay.paid_at = enrollment.starts_at
end

Payment.find_or_create_by!(program_enrollment: enrollment, stripe_payment_intent_id: "pi_seed_ksf_renewal") do |pay|
  pay.purchaser_user = family
  pay.amount_cents = offering.price_cents
  pay.currency = offering.currency
  pay.status = :paid
  pay.payment_type = :renewal
  pay.stripe_invoice_id = "in_seed_ksf_renewal"
  pay.stripe_charge_id = "ch_seed_ksf_renewal"
  pay.paid_at = enrollment.starts_at + 10.days
end

[child_one, child_two].each do |member|
  pm = ProgramMembership.find_or_initialize_by(program_enrollment: enrollment, household_member: member)
  pm.assign_attributes(
    status: :active,
    eligible: true,
    starts_at: enrollment.starts_at,
    ends_at: enrollment.ends_at
  )
  pm.save!

  next if pm.passes.exists?

  Passes::GenerateForMembership.call(
    membership: pm,
    pass_kind: :monthly,
    valid_from: enrollment.starts_at,
    valid_until: enrollment.ends_at,
    redemption_limit: 6
  )
end

taylor_pass = child_one.passes.first
jordan_pass = child_two.passes.first

if taylor_pass && jordan_pass && taylor_pass.redemptions.none?
  ApplicationRecord.transaction do
    Redemption.create!(
      pass: taylor_pass,
      program: program,
      location: rink,
      household_member: child_one,
      redeemed_by_user: staff_user,
      redeemed_at: 3.days.ago,
      status: :approved,
      notes: "Seed: weekday public skate"
    )
    taylor_pass.increment!(:redemption_count)

    Redemption.create!(
      pass: taylor_pass,
      program: program,
      location: rink,
      household_member: child_one,
      redeemed_by_user: owner_staff,
      redeemed_at: 1.day.ago,
      status: :approved,
      notes: "Seed: evening session"
    )
    taylor_pass.increment!(:redemption_count)

    Redemption.create!(
      pass: jordan_pass,
      program: program,
      location: rink,
      household_member: child_two,
      redeemed_by_user: staff_user,
      redeemed_at: 2.days.ago,
      status: :approved
    )
    jordan_pass.increment!(:redemption_count)

    Redemption.create!(
      pass: jordan_pass,
      program: program,
      location: rink,
      household_member: child_two,
      redeemed_by_user: staff_user,
      redeemed_at: 12.hours.ago,
      status: :denied,
      denial_reason: "Seed: demo denial (e.g. wrong session)"
    )
  end
end

puts "Seeded PassEngine demo data."
puts "  Admin:    #{admin.email} / password"
puts "  Staff:    #{staff_user.email} / password (Riverside Ice Arena)"
puts "  Owner:    #{owner_staff.email} / password (can add locations & team)"
puts "  Family:   #{family.email} / password"
puts "  Passes:   #{Pass.count} total"
puts "  Payments: #{Payment.count} total (purchaser: #{family.email})"
puts "  Redemptions: #{Redemption.count} total (see staff portal → Redemptions)"
