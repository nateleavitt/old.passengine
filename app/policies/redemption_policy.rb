class RedemptionPolicy < ApplicationPolicy
  def index?
    user.present? && user.location_staffs.active.exists?
  end

  def create?
    user.present? && user.location_staffs.active.exists?(location_id: record.id)
  end
end
