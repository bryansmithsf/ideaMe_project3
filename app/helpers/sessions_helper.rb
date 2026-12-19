module SessionsHelper
  def login(user)
    reset_session # guard against session fixation
    session[:user_id] = user.id
    @current_user = user
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def logout
    reset_session
    @current_user = nil
  end
end
