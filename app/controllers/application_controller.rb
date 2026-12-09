class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  before_action :require_login
  helper_method :current_user

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_login
    redirect_to new_session_path, alert: "Sign in to continue." unless current_user
  end

  def sign_in(user)
    reset_session
    session[:user_id] = user.id
  end
end
