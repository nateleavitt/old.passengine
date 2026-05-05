class ProgramPolicy < ApplicationPolicy
  def index?
    user.present? && user.program_admins.active.exists?
  end

  def show?
    user.present? && user.program_admin_for?(record)
  end

  def create?
    user.present?
  end

  def update?
    show?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:program_admins).where(program_admins: { user_id: user.id, active: true })
    end
  end
end
