# module definition is not necessary
module Following
  extend ActiveSupport::Concern

  included do
    has_many :follows,
             foreign_key: :source_id,
             class_name: "FollowingRelationship"
    has_many :followed_users,
             through: :follows,
             source: :target
    # also provides followed_user_ids (note pluralisation)

    has_many :reverse_follows,
             foreign_key: :target_id,
             class_name: "FollowingRelationship"
    has_many :followers,
             through: :reverse_follows,
             source: :source

    # also available: module ClassMethods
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

  def can_follow?(user)
    user != self
  end
end
