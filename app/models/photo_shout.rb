class PhotoShout < ApplicationRecord
  MAX_BYTES = 5.megabytes
  CONTENT_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  has_one_attached :image

  attr_reader :upload

  validate :valid_upload
  before_save :attach_upload, if: :upload

  def upload=(file)
    @upload = file if file.is_a?(ActionDispatch::Http::UploadedFile)
  end

  def self.allowed_content_type(io)
    actual_type = Marcel::MimeType.for(io)
    actual_type if CONTENT_TYPES.include?(actual_type)
  end

  private

  def valid_upload
    if upload
      if upload.size > MAX_BYTES
        errors.add(:image, "must be no larger than 5 MB")
      else
        @upload_content_type = self.class.allowed_content_type(upload.tempfile)
        errors.add(:image, "must be a JPEG, PNG, GIF, or WebP") unless @upload_content_type
      end
    elsif !image.attached?
      errors.add(:image, "must be selected")
    end
  end

  def attach_upload
    self.image = { io: upload.tempfile, filename: upload.original_filename,
                   content_type: @upload_content_type, identify: false }
  end
end
