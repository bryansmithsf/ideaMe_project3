class SessionsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.confirm(user_params)
    if @user
      login(@user)
      flash[:success] = "Successfully logged in."
      redirect_to @user, status: :see_other
    else
      flash[:error] = "Incorrect email or password."
      redirect_to login_path, status: :see_other
    end
  end

  def destroy
    logout
    flash[:success] = "Successfully logged out."
    redirect_to root_path, status: :see_other
  end

  private

  def user_params
    params.require(:user).permit(:email, :password)
  end
end
