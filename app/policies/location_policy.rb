class LocationPolicy < ApplicationPolicy
  def show?
    user.present? && user.location_staff_for?(record)
  end

  # Team list at this location (any staff role).
  def view_team?
    show?
  end

  # Invite or reactivate staff (owners and managers; only owners may assign owner).
  def manage_team?
    user.present? && user.location_staffs.active.exists?(location: record, role: %i[owner manager])
  end

  # Promote another user to location owner (existing owners only).
  def assign_owner_role?
    user.present? && user.location_staffs.active.exists?(location: record, role: :owner)
  end

  # Register an additional venue (location owners only).
  def create?
    user.present? && user.location_staffs.active.exists?(role: :owner)
  end

  # Paid enrollments for programs at this location (managers and owners only).
  def view_purchasers?
    manage_team?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:location_staffs).where(location_staffs: { user_id: user.id, active: true })
    end
  end
end
