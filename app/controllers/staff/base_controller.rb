module Staff
  class BaseController < ApplicationController
    layout "staff"

    before_action :require_login
    before_action :require_location_staff
    before_action :set_current_location

    helper_method :current_location, :staff_can_manage_team?, :staff_can_add_locations?, :staff_can_view_purchasers?

    private

    def require_login
      redirect_to staff_sign_in_path, alert: "Please sign in." unless current_user
    end

    def require_location_staff
      redirect_to root_path, alert: "Staff access required." unless current_user.location_staffs.active.exists?
    end

    def set_current_location
      @current_location = resolve_location
      session[:staff_location_id] = @current_location&.id
      redirect_to root_path, alert: "No location assigned." if @current_location.nil?
    end

    def resolve_location
      scope = policy_scope(::Location)
      if session[:staff_location_id].present?
        loc = scope.find_by(id: session[:staff_location_id])
        return loc if loc
      end
      scope.first
    end

    def current_location
      @current_location
    end

    def staff_can_manage_team?
      return false unless current_location

      policy(current_location).manage_team?
    end

    def staff_can_add_locations?
      policy(Location.new).create?
    end

    def staff_can_view_purchasers?
      return false unless current_location

      policy(current_location).view_purchasers?
    end
  end
end
