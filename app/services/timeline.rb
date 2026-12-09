class Timeline
  def initialize(user)
    @user = user
  end

  def shouts
    own = Shout.where(user: @user)
    followed = Shout.where(user_id: @user.followed_users.select(:id))
    own.or(followed).recent.with_content
  end
end
