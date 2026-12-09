class HashtagsController < ApplicationController
  def show
    @search = Search.new("##{params[:id]}", hashtag: true)
  end
end
