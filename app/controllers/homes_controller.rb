class HomesController < ApplicationController
  skip_before_action :require_login

  def show
    redirect_to dashboard_path if current_user
  end
end
