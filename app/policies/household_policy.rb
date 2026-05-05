class HouseholdPolicy < ApplicationPolicy
  def create?
    user.present? && record.owner_user_id == user.id
  end

  def show?
    user.present? && record.owner_user_id == user.id
  end

  def update?
    show?
  end

  def manage_members?
    show?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(owner_user_id: user.id)
    end
  end
end
