class PhotoShoutsController < ApplicationController
  def create
    photo = PhotoShout.new(upload: params.expect(photo_shout: [ :image ])[:image])
    shout = current_user.shouts.build(content: photo)

    if shout.save
      redirect_to dashboard_path, status: :see_other
    else
      redirect_to dashboard_path, alert: photo.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def show
    photo = Shout.where(content_type: "PhotoShout").find(params[:id]).content
    return head :not_found unless photo&.image&.attached?

    expires_now
    send_data photo.image.download, type: photo.image.content_type, disposition: "inline"
  rescue ActiveStorage::FileNotFoundError
    head :not_found
  end
end
