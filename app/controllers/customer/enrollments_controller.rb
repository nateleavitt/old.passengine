module Customer
  class EnrollmentsController < BaseController
    before_action :set_household

    def index
      @enrollments = @household.program_enrollments.includes(:program, :program_offering).order(created_at: :desc)
    end

    def show
      @enrollment = @household.program_enrollments.find(params[:id])
      authorize @enrollment
    end

    private

    def set_household
      @household = current_user.owned_households.first
      redirect_to new_customer_household_path, alert: "Create a household first." if @household.nil?
    end
  end
end
