class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  protect_from_forgery with: :exception

  include SessionsHelper

  # Links to ideas or users that no longer exist (or never did) send the
  # visitor back to the home page instead of showing an error page.
  rescue_from ActiveRecord::RecordNotFound do
    flash[:error] = "Sorry, we couldn't find that page."
    redirect_to root_path, status: :see_other
  end

  private

  def require_login(message = "Please login first.")
    return if logged_in?

    flash[:error] = message
    redirect_to login_path, status: :see_other
  end
end
