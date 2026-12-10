class SearchesController < ApplicationController
  def show
    search = params[:search]
    query = search.permit(:q)[:q] if search.is_a?(ActionController::Parameters)
    @search = Search.new(query)
  end
end
