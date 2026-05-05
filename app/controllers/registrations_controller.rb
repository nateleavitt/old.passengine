class RegistrationsController < ApplicationController
  layout "application"

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @user.status = :active

    if @user.save
      session[:user_id] = @user.id
      Current.user = @user
      redirect_to customer_root_path, notice: "Account created. Set up your household to continue."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name, :phone)
  end
end
