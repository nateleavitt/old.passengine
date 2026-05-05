module Staff
  class DashboardController < BaseController
    def index
      @recent = Redemption.where(location: current_location).order(redeemed_at: :desc).limit(10).includes(:pass, :household_member)
      @program_locations = current_location.program_locations.active_links.includes(:program)
    end
  end
end
