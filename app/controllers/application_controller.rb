require "pagy"

class ApplicationController < ActionController::Base
  include ::Pagy::Method
  include Pundit::Authorization

  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_current_request_context
  helper_method :current_user, :current_location, :staff_switchable_locations

  # Staff sign-in uses the staff layout before a location is chosen; real value comes from `Staff::BaseController`.
  def current_location
    nil
  end

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def set_current_request_context
    Current.user = User.find_by(id: session[:user_id])
    Current.request_id = request.request_id
  end

  def current_user
    Current.user
  end

  def staff_switchable_locations
    return ::Location.none unless current_user

    policy_scope(::Location).order(:name)
  end

  def require_login
    redirect_to sign_in_path, alert: "Please sign in." unless current_user
  end

  def user_not_authorized
    redirect_to root_path, alert: "You are not allowed to do that."
  end
end
