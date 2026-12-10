class FollowingRelationshipsController < ApplicationController
  def create
    unless current_user.can_follow?(target_user)
      return redirect_to target_user, alert: "You cannot follow yourself.", status: :see_other
    end

    current_user.follow target_user
    redirect_to target_user, notice: "Now following #{target_user.username}", status: :see_other
  end

  def destroy
    current_user.unfollow target_user
    redirect_to target_user, notice: "No longer following #{target_user.username}", status: :see_other
  end

  private

  # "extract method" 'pattern'
  def target_user
    @_target_user ||= User.find(params[:user_id])
  end
end
