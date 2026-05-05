module Customer
  class HouseholdsController < BaseController
    before_action :set_household, only: %i[show edit update]

    def new
      @household = Household.new
      redirect_to customer_household_path, notice: "You already have a household." if current_user.owned_households.exists?
    end

    def create
      @household = current_user.owned_households.build(household_params)
      @household.status = :active
      authorize @household

      if @household.save
        redirect_to customer_household_members_path, notice: "Household created. Add family members next."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show
      authorize @household
    end

    def edit
      authorize @household
    end

    def update
      authorize @household
      if @household.update(household_params)
        redirect_to customer_household_path, notice: "Household updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_household
      @household = current_user.owned_households.first
      redirect_to new_customer_household_path, alert: "Create a household first." if @household.nil?
    end

    def household_params
      params.require(:household).permit(:name)
    end
  end
end
