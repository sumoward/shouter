class ApplicationController < ActionController::Base
  include Oath::ControllerHelpers
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception
  before_action :require_login

  private

  def require_login
    redirect_to new_session_path, alert: "Sign in to continue." unless signed_in?
  end

  def start_session(user)
    reset_session
    sign_in(user)
  end
end
