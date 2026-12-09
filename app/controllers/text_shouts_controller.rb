class TextShoutsController < ApplicationController
  def create
    text = TextShout.new(params.expect(text_shout: [ :body ]))
    shout = current_user.shouts.build(content: text)

    if shout.save
      redirect_to dashboard_path, status: :see_other
    else
      redirect_to dashboard_path, alert: text.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
