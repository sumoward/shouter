class TextShoutsController < ApplicationController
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
    TextShout.new(shout_parameters)
  end

  def shout_parameters
    params.expect(text_shout: [ :body ])
  end
end
