class PassPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    return false unless user.present?

    member = record.household_member
    return true if member.user_id == user.id
    return true if member.household.owner_user_id == user.id

    false
  end

  def redeem?
    return false unless user.present?

    program_id = record.program_id
    locations = ::Location.joins(:program_locations).where(
      program_locations: { program_id: program_id, status: :active }
    )
    user.location_staffs.active.exists?(location: locations)
  end
end
