module Virtues::ReportHelper
  # The gauge's arc is 100 long and fills in proportion to the average out of 5.
  def gauge_length(average)
    (average * 20).round(1)
  end

  def trend_direction(change)
    return "steady" if change.zero?

    change.positive? ? "up" : "down"
  end
end
