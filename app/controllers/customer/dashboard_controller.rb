module Customer
  class DashboardController < BaseController
    def index
      @household = current_user.owned_households.first
      redirect_to new_customer_household_path, notice: "Create your household to get started." if @household.nil?
    end
  end
end
