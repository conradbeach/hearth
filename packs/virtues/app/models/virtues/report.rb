# How a user is doing on their active virtues together over the last 60 days. Days without a check-in and virtues there
# was no opportunity to practice don't count for or against them.
class Virtues::Report
  DAYS = 60
  TREND_DAYS = 30
  # With fewer check-ins than this to compare against, a day or two would decide the trend.
  MINIMUM_EARLIER_CHECK_INS = 7
  HIGHLIGHTS = 2

  Standing = Data.define(:virtue, :average)

  def initialize(user)
    @virtues = user.virtues.active.to_a
    @today = Virtues.today
  end

  def average
    average_of(ratings_within(DAYS))
  end

  # How far the last 30 days' average is above or below the 30 days' before, or nil until there's enough to compare.
  def change
    recent = average_of(ratings_within(TREND_DAYS))
    earlier = ratings_within(TREND_DAYS, ending: @today - TREND_DAYS)
    return if recent.nil? || earlier.distinct.count(:rated_on) < MINIMUM_EARLIER_CHECK_INS

    recent - average_of(earlier)
  end

  def strongest
    standings.first(HIGHLIGHTS)
  end

  # Weakest first. Leaves out the strongest, when there are too few virtues for both.
  def weakest
    standings.drop(HIGHLIGHTS).last(HIGHLIGHTS).reverse
  end

  private

  def ratings_within(days, ending: @today)
    Virtues::Rating.scored.where(virtue: @virtues, rated_on: (ending - days + 1)..ending)
  end

  def average_of(ratings)
    ratings.average(:score)&.round(1)
  end

  def standings
    @standings ||= begin
      averages = ratings_within(DAYS).group(:virtue_id).average(:score)
      @virtues.select { averages.key?(it.id) }
        .sort_by.with_index { |virtue, index| [-averages[virtue.id], index] }
        .map { Standing.new(virtue: it, average: averages[it.id].round(1)) }
    end
  end
end
