# Today's rating of one virtue.
class Virtues::RatingsController < ApplicationController
  before_action :set_rating

  def edit
    @check_in = Virtues::CheckIn.new(Current.user)
  end

  def update
    @rating.update!(score: params[:score].presence, note: params[:note])
    next_virtue = Virtues::CheckIn.new(Current.user).next_virtue(after: @virtue)

    redirect_to next_virtue ? edit_virtue_rating_path(next_virtue) : report_path
  end

  private

  def set_rating
    @virtue = Current.user.virtues.active.find(params.expect(:virtue_id))
    @rating = @virtue.ratings.find_or_initialize_by(rated_on: Virtues.today)
  end
end
