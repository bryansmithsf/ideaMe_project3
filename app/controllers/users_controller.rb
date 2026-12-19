class UsersController < ApplicationController
  before_action :set_user, only: [ :show, :edit, :update, :destroy ]
  before_action :require_login, only: [ :edit, :update, :destroy ]
  before_action :require_self, only: [ :edit, :update, :destroy ]

  def index
    redirect_to ideas_path
  end

  def new
    @user = User.new
  end

  def create
    # Users without an avatar get the default image (see User#avatar_image).
    @user = User.new(user_params)

    if @user.save
      login(@user)
      flash[:success] = "Welcome to ideaMe! Get ready to share your amazing ideas!"
      redirect_to user_path(@user)
    else
      flash[:error] = @user.errors.full_messages.join(", ")
      redirect_to new_user_path
    end
  end

  def show
    @ideas = @user.ideas.newest_first
  end

  def edit
  end

  def update
    attributes = update_params

    if sensitive_change?(attributes) && !@user.authenticate(params.dig(:user, :current_password).to_s)
      flash[:error] = "Please enter your current password to change your email or password."
      return redirect_to user_edit_path(@user), status: :see_other
    end

    if @user.update(attributes)
      flash[:notice] = "Successfully Updated!"
      redirect_to @user, status: :see_other
    else
      flash[:error] = @user.errors.full_messages.join(", ")
      redirect_to user_edit_path(@user), status: :see_other
    end
  end

  def destroy
    @user.destroy
    logout
    flash[:error] = "Your profile and all of your ideas have been deleted"
    redirect_to root_path, status: :see_other
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def require_self
    return if current_user == @user

    flash[:error] = "You are not authorized to perform this function."
    redirect_back fallback_location: root_path, status: :see_other
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :avatar, :password, :password_confirmation)
  end

  # Blank password fields on the edit form mean "keep my current password".
  def update_params
    attributes = user_params
    if attributes[:password].blank?
      attributes.delete(:password)
      attributes.delete(:password_confirmation)
    end
    attributes
  end

  def sensitive_change?(attributes)
    attributes[:password].present? ||
      (attributes.key?(:email) && attributes[:email].to_s.casecmp(@user.email.to_s) != 0)
  end
end
