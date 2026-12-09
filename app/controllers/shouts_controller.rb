class ShoutsController < ApplicationController
  def show
    @shout = Shout.with_content.find(params[:id])
  end
end
