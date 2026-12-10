class TextShoutsController < ApplicationController
  def create
    content = build_content
    @shout = current_user.shouts.build(content: content)
    if @shout.save
      redirect_to dashboard_path
    else
      @dashboard = Dashboard.new(current_user, text_shout: content)
      flash.now.alert = content.errors.full_messages.to_sentence.presence || "Could not shout"
      render "dashboards/show", status: :unprocessable_content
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
