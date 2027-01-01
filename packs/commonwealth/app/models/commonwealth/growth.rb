# How everything a civilization has grows until its next change.
#
# Producers are themselves produced (towns found villages, which found farms, which grow food), so each amount is a
# polynomial in the seconds since the last change: with 2 towns, villages grow by t, farms by t², and food by t³.
# That makes the amounts exact after any time away, without simulating it, and lets the browser count up between
# requests from the same coefficients.
class Commonwealth::Growth
  # starting: amounts by key. producers: for each key that's produced, what makes it and each one's rate per second.
  # constants: rates per second that don't depend on a producer.
  def initialize(starting:, producers:, constants: {})
    @starting = starting
    @producers = producers
    @constants = constants
  end

  # Each key's coefficients, lowest power first: [5, 2] is 5 + 2t.
  def curves
    @curves ||= @starting.keys.index_with { curve(it) }
  end

  def amounts(seconds)
    curves.transform_values { |coefficients| coefficients.reverse.reduce(0.0) { |sum, c| (sum * seconds) + c } }
  end

  private

  def curve(key)
    @coefficients ||= {}
    @coefficients[key] ||= [@starting[key].to_f, *integral(rate(key))]
  end

  # The coefficients of how fast the key's amount grows.
  def rate(key)
    @producers.fetch(key, {}).reduce([@constants.fetch(key, 0.0)]) do |sum, (producer, per_second)|
      produced = curve(producer).map { it * per_second }
      Array.new([sum.size, produced.size].max) { (sum[it] || 0) + (produced[it] || 0) }
    end
  end

  def integral(coefficients)
    coefficients.each_with_index.map { |coefficient, power| coefficient / (power + 1) }
  end
end
