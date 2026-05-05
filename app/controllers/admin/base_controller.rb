module Admin
  class BaseController < ApplicationController
    layout "admin"

    before_action :require_login
    before_action :require_program_admin

    private

    def require_program_admin
      redirect_to root_path, alert: "Program admin access required." unless current_user.program_admins.active.exists?
    end
  end
end
