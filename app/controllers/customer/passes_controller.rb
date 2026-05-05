module Customer
  class PassesController < BaseController
    def index
      @household = current_user.owned_households.first
      redirect_to new_customer_household_path, alert: "Create a household first." if @household.nil?

      member_ids = @household.household_members.pluck(:id)
      @passes = Pass.where(household_member_id: member_ids).includes(:program, :household_member).order(valid_until: :desc)
    end
  end
end
