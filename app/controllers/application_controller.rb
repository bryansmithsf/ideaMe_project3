class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  protect_from_forgery with: :exception

  include SessionsHelper

  private

  def require_login
    return if current_user

    flash[:error] = "Please login first."
    redirect_to login_path, status: :see_other
  end
end
