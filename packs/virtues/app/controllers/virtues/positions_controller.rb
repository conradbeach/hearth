class Virtues::PositionsController < ApplicationController
  def update
    Current.user.virtues.active.find(params.expect(:virtue_id)).move(params.expect(:direction))
    redirect_to virtues_path
  end
end
