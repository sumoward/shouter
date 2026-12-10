class PhotoShoutsController < ApplicationController
  def create
    content = build_content
    @shout = current_user.shouts.build(content: content)
    if @shout.save
      redirect_to dashboard_path
    else
      flash.alert = content.errors.full_messages.to_sentence.presence || "Could not shout"
      redirect_to dashboard_path
    end
  end

  private

  def build_content
    upload = params.expect(photo_shout: [ :image ])[:image]
    PhotoShout.new(image: upload.is_a?(ActionDispatch::Http::UploadedFile) ? upload : nil)
  end
end
