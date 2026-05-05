module Staff
  class SessionsController < ApplicationController
    layout "staff"

    def new
      if current_user
        if current_user.location_staffs.active.exists?
          redirect_to staff_root_path
        else
          redirect_to root_path, alert: "This account does not have staff or owner access."
        end
        return
      end
    end

    def create
      user = User.find_by(email: params[:email].to_s.strip.downcase)

      unless user&.authenticate(params[:password])
        flash.now[:alert] = "Invalid email or password."
        return render :new, status: :unprocessable_entity
      end

      unless user.location_staffs.active.exists?
        flash.now[:alert] = "No staff or owner access for this account."
        return render :new, status: :unprocessable_entity
      end

      session[:user_id] = user.id
      Current.user = user
      user.update_column(:last_login_at, Time.current)
      redirect_to staff_root_path, notice: "Welcome back."
    end
  end
end
