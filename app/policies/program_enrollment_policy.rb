class ProgramEnrollmentPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    return false unless user.present?

    record.purchaser_user_id == user.id || user.program_admin_for?(record.program)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.left_joins(program: :program_admins).where(
        "program_enrollments.purchaser_user_id = ? OR program_admins.user_id = ?",
        user.id,
        user.id
      ).distinct
    end
  end
end
