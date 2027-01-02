# Opens the app where it left off: at the next virtue to rate, or at the report once they all are.
class Virtues::CheckInsController < ApplicationController
  def show
    check_in = Virtues::CheckIn.new(Current.user)

    if check_in.virtues.empty?
      redirect_to virtues_path
    elsif check_in.complete?
      redirect_to report_path
    else
      redirect_to edit_virtue_rating_path(check_in.next_virtue)
    end
  end
end
