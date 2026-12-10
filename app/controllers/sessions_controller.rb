class SessionsController < ApplicationController
  skip_before_action :require_login, only: [ :new, :create ]
  rate_limit to: 10, within: 3.minutes, by: -> { request.remote_addr }, only: :create

  def new
  end

  def create
    credentials = session_params
    user = authenticate_session(credentials) if credentials[:email].present? && credentials[:password].present?

    if user
      start_session(user)
      redirect_to root_path
    else
      flash.now.alert = "Email or password is incorrect."
      render :new
    end
  end

  def destroy
    sign_out
    reset_session
    redirect_to root_path, status: :see_other
  end

  private

  def session_params
    params.expect(session: [ :email, :password ])
  end
end
