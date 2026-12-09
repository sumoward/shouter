module Following
  extend ActiveSupport::Concern

  included do
    has_many :follows, foreign_key: :source_id, class_name: "FollowingRelationship",
             inverse_of: :source, dependent: :destroy
    has_many :followed_users, through: :follows, source: :target
    has_many :reverse_follows, foreign_key: :target_id, class_name: "FollowingRelationship",
             inverse_of: :target, dependent: :destroy
    has_many :followers, through: :reverse_follows, source: :source
  end

  def follows?(user)
    follows.exists?(target: user)
  end

  def follow(user)
    follows.create_or_find_by!(target: user)
  end

  def unfollow(user)
    follows.where(target: user).delete_all
  end
end
