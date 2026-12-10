class Timeline
  extend ActiveModel::Naming

  def initialize(user)
    @user = user
  end

  def to_partial_path
    "timelines/timeline"
  end

  def shouts
    own = Shout.where(user: @user)
    followed = Shout.where(user_id: @user.followed_users.select(:id))
    own.or(followed).includes(:user, :content)
  end
end
