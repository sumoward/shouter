class PhotoShout < ApplicationRecord
  IMAGE_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze
  MAX_IMAGE_BYTES = 5.megabytes

  has_attached_file :image, styles: { shout: "200x200" }
  validates_attachment :image, presence: true, content_type: { content_type: IMAGE_TYPES },
                       size: { less_than_or_equal_to: MAX_IMAGE_BYTES }
end
