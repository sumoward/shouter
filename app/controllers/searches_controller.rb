class SearchesController < ApplicationController
  def show
    query = params[:search]
    term = query.permit(:q)[:q] if query.is_a?(ActionController::Parameters)
    @search = Search.new(term)
  end
end
