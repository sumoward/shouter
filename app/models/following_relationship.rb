class FollowingRelationship < ApplicationRecord
  belongs_to :source, class_name: "User", optional: false
  belongs_to :target, class_name: "User", optional: false

  validate :different_users

  private

  def different_users
    errors.add(:target, "cannot be yourself") if source_id.present? && source_id == target_id
  end
end
