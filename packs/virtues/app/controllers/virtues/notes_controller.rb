# The notes written with ratings, newest first, for every virtue or just one.
class Virtues::NotesController < ApplicationController
  before_action :set_virtue, if: -> { params.key?(:virtue_id) }

  def index
    @virtues = Current.user.virtues.where(id: Virtues::Rating.noted.select(:virtue_id)).order(:name)
    @days = Virtues::Rating.noted.where(virtue: @virtue || @virtues).newest_first.group_by(&:rated_on)
  end

  private

  def set_virtue
    @virtue = Current.user.virtues.find(params.expect(:virtue_id))
  end
end
