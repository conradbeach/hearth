# Something settlers build. It makes a resource or founds another building, for as long as it stands. With a
# `price_growth` of 1.03, each one costs 3% more than the last.
Commonwealth::Building = Data.define(:key, :name, :description, :produces, :per_second, :cost, :price_growth,
  :unlocked_by) do
  def self.all
    @all ||= Commonwealth::Era.all.flat_map(&:buildings)
  end

  def self.find(key)
    all.find { it.key == key.to_sym } or raise ActiveRecord::RecordNotFound, "No building named #{key}"
  end

  def self.from_catalog(key:, produces:, price_growth: 1, **attributes)
    new(key: key.to_sym, produces: produces.to_sym, price_growth:, **attributes)
  end

  def unlocked?(amounts)
    unlocked_by.all? { |key, needed| amounts[key] >= needed }
  end

  # What the next one costs.
  def price(amounts)
    return cost if price_growth == 1

    cost.transform_values { it * (price_growth**amounts[key].floor) }
  end

  # How many the amounts can pay for.
  def affordable(amounts)
    price(amounts).map { |key, needed| affordable_times(amounts[key] / needed.to_f) }.min
  end

  # What the next `count` cost together.
  def total_price(count, amounts)
    times = price_growth == 1 ? count : ((price_growth**count) - 1) / (price_growth - 1)
    price(amounts).transform_values { it * times }
  end

  private

  # How many can be bought with this many times the price of the next one. The prices are a geometric series, and the
  # rounding keeps a logarithm that falls a hair short of a whole number from losing one.
  def affordable_times(ratio)
    return ratio.floor if price_growth == 1

    (Math.log(1 + (ratio * (price_growth - 1))) / Math.log(price_growth)).round(9).floor
  end
end
