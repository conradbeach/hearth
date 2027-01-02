class Virtues::ReportsController < ApplicationController
  def show
    @report = Virtues::Report.new(Current.user)
    @check_in = Virtues::CheckIn.new(Current.user)
  end
end
