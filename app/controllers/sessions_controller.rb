class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create

  def new
  end

  def create
    credentials = params.expect(session: %i[email password])
    user = User.authenticate_by(email: credentials[:email], password: credentials[:password])

    if user
      sign_in(user)
      redirect_to dashboard_path
    else
      flash.now.alert = "Email or password is incorrect."
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    reset_session
    redirect_to root_path, status: :see_other
  end
end
