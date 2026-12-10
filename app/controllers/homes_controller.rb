class HomesController < ApplicationController
  skip_before_action :require_login

  before_action :check_logged_in_user
  def show
  end

  private
  def check_logged_in_user
    if signed_in?
      redirect_to dashboard_path
    end
  end
end
