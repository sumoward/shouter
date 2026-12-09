class Shout < ApplicationRecord
  belongs_to :user
  belongs_to :content, polymorphic: true, autosave: true, dependent: :destroy

  scope :recent, -> { order(created_at: :desc, id: :desc) }
  scope :with_content, -> { includes(:user, :content) }
end
