class SessionsController < ApplicationController
  layout "application"

  def new
    return unless current_user

    return redirect_to admin_root_path if current_user.program_admins.active.exists?
    return redirect_to staff_root_path if current_user.location_staffs.active.exists?
    redirect_to customer_root_path
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      Current.user = user
      user.update_column(:last_login_at, Time.current)
      redirect_after_sign_in(user)
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Signed out."
  end

  private

  def redirect_after_sign_in(user)
    return redirect_to admin_root_path if user.program_admins.active.exists?
    return redirect_to staff_root_path if user.location_staffs.active.exists?
    return redirect_to customer_root_path if user.owned_households.exists?

    redirect_to customer_root_path, notice: "Welcome back."
  end
end
