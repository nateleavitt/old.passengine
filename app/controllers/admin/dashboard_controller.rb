module Admin
  class DashboardController < BaseController
    def index
      @programs = policy_scope(Program).includes(:program_enrollments, :program_locations)
    end
  end
end
