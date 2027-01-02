class Virtues::RetirementsController < ApplicationController
  before_action :set_virtue

  def create
    @virtue.retire
    redirect_to virtues_path
  end

  def destroy
    @virtue.restore
    redirect_to virtues_path, status: :see_other
  end

  private

  def set_virtue
    @virtue = Current.user.virtues.find(params.expect(:virtue_id))
  end
end
