class Dashboard
  def initialize(user, text_shout: TextShout.new)
    @user = user
    @text_shout = text_shout
  end

  def new_text_shout
    @text_shout
  end

  def new_photo_shout
    PhotoShout.new
  end

  def timeline
    Timeline.new(@user)
  end
end
