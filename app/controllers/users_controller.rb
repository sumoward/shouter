class UsersController < ApplicationController
  skip_before_action :require_login, only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: %i[email password username]))

    if @user.save
      sign_in(@user)
      redirect_to dashboard_path
    else
      render :new, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:email, :taken)
    render :new, status: :unprocessable_content
  end

  def show
    @user = User.find(params[:id])
    @shouts = @user.shouts.recent.with_content
  end

  def index
    @users = User.order(:username, :id)
  end
end
