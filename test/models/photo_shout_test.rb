require "test_helper"
require "tempfile"

class PhotoShoutTest < ActiveSupport::TestCase
  test "an oversized upload is rejected before attachment" do
    Tempfile.create([ "photo", ".png" ]) do |file|
      file.truncate(PhotoShout::MAX_BYTES + 1)
      upload = ActionDispatch::Http::UploadedFile.new(tempfile: file, filename: "photo.png")
      photo = PhotoShout.new(upload: upload)

      refute photo.valid?
      assert_includes photo.errors[:image], "must be no larger than 5 MB"
      refute photo.image.attached?
    end
  end

  # test "the truth" do
  #   assert true
  # end
end
