module Customer
  class HouseholdMembersController < BaseController
    before_action :set_household

    def index
      authorize @household, :manage_members?
      @members = @household.household_members.order(:role, :last_name, :first_name)
    end

    def new
      authorize @household, :manage_members?
      @member = @household.household_members.build(role: :child)
    end

    def create
      authorize @household, :manage_members?
      @member = @household.household_members.build(member_params)
      @member.active = true if @member.active.nil?

      if @member.save
        redirect_to customer_household_members_path, notice: "Member added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def set_household
      @household = current_user.owned_households.first
      redirect_to new_customer_household_path, alert: "Create a household first." if @household.nil?
    end

    def member_params
      params.require(:household_member).permit(
        :first_name,
        :last_name,
        :role,
        :date_of_birth,
        :gender
      )
    end
  end
end
