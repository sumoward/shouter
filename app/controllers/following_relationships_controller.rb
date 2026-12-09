class FollowingRelationshipsController < ApplicationController
  def create
    if target_user == current_user
      redirect_to target_user, alert: "You cannot follow yourself.", status: :see_other
    else
      current_user.follow(target_user)
      redirect_to target_user, notice: "Now following #{target_user.username}", status: :see_other
    end
  end

  def destroy
    current_user.unfollow(target_user)
    redirect_to target_user, notice: "No longer following #{target_user.username}", status: :see_other
  end

  private

  def target_user
    @target_user ||= User.find(params[:user_id])
  end
end
