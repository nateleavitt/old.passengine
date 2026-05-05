class HouseholdMemberPolicy < ApplicationPolicy
  def show?
    HouseholdPolicy.new(user, record.household).show?
  end

  def create?
    HouseholdPolicy.new(user, record).show?
  end
end
