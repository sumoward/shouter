
class UsersController < ApplicationController
  skip_before_action :require_login, only: [ :new, :create ]
  rate_limit to: 10, within: 3.minutes, by: -> { request.remote_addr }, only: :create

  def new
    @user = User.new
  end

  def create
    @user = sign_up(user_params)

    if @user.persisted?
      start_session(@user)
      redirect_to root_path
    else
      render :new
    end
  rescue ActiveRecord::RecordNotUnique
    @user = User.new(user_params.except(:password))
    @user.errors.add(:email, :taken)
    render :new
  end

  def show
    @user = User.find(params[:id])
  end

  def index
    @users = User.all
  end

  private

  def user_params
    params.expect(user: [ :email, :password, :username ])
  end
end
