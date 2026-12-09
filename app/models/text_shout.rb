class TextShout < ApplicationRecord
  MAX_LENGTH = 280
  HASHTAG_PATTERN = /#[a-zA-Z0-9_]+/

  validates :body, presence: true, length: { maximum: MAX_LENGTH }
end
