# A user's civilization: what it had at its last change and what it has discovered. What it has now is worked out from
# those (see Commonwealth::Growth), so nothing runs while nobody's playing.
class Commonwealth::Civilization < ApplicationRecord
  RESOURCES = [:settlers, :food, :timber, :knowledge].freeze
  STARTING = { settlers: 20, food: 100 }.freeze
  SETTLERS_PER_SECOND = 0.1
  FOUNDED_YEAR = 1607
  # Time away shorter than this isn't worth a summary.
  AWAY_AFTER = 5.minutes

  belongs_to :user

  attribute :quantities, default: -> { STARTING }

  validates :name, presence: true

  before_create { self.quantities_at = self.seen_at = Time.current }

  def amounts(at: Time.current)
    growth.amounts(at - quantities_at)
  end

  def growth
    settlers = SETTLERS_PER_SECOND * multiplier(:settlers)
    Commonwealth::Growth.new(starting:, producers:, constants: { settlers: })
  end

  # Builds one, a quarter of what's affordable, or all of it. Returns how many were built.
  def build(building, portion: "one")
    change do |amounts|
      next 0 unless building.unlocked?(amounts)

      affordable = affordable(building.cost, amounts)
      count = { "one" => [affordable, 1].min, "quarter" => affordable / 4, "all" => affordable }.fetch(portion)
      spend(building.cost, amounts, times: count)
      amounts[building.key] += count
      count
    end
  end

  # Returns whether the technology was discovered.
  def discover(technology)
    change do |amounts|
      next false unless available_technologies.include?(technology)
      next false if affordable(technology.cost, amounts).zero?

      spend(technology.cost, amounts)
      self.discoveries += [technology.key.to_s]
      true
    end
  end

  def discovered
    Commonwealth::Technology.all.select { discoveries.include?(it.key.to_s) }
  end

  # The next few undiscovered. The last of the era comes only after all the others.
  def available_technologies
    *others, last = Commonwealth::Technology.all - discovered
    others.any? ? others.first(3) : [last].compact
  end

  def era_complete?
    available_technologies.empty?
  end

  def year
    discovered.map(&:year).max || FOUNDED_YEAR
  end

  # What it has discovered and what had happened in the real colonies by then, latest first.
  def chronicle
    (discovered + Commonwealth::Event.all.select { it.year <= year }).sort_by.with_index { |entry, i| [entry.year, i] }
      .reverse
  end

  # How much of the settlement the scene shows: 1 is a few cabins and 4 a port city.
  def stage
    towns, villages = amounts.values_at(:town, :village)
    return 4 if towns >= 10
    return 3 if towns >= 1

    villages >= 1 ? 2 : 1
  end

  # What has been added since the civilization was last seen, or nothing if that was only a moment ago. Seeing it
  # starts the next absence.
  def welcome_back
    now = Time.current
    away_since = seen_at
    update!(seen_at: now)
    return {} if now - away_since < AWAY_AFTER

    before = amounts(at: away_since)
    amounts(at: now).to_h { |key, amount| [key, amount.floor - before[key].floor] }
      .select { |_, gained| gained.positive? }
  end

  private

  # Brings the amounts up to now and yields them to be changed, one change at a time so that none is paid for twice.
  def change
    with_lock do
      now = Time.current
      current = amounts(at: now)
      result = yield current
      update!(quantities: current, quantities_at: now, seen_at: now)
      result
    end
  end

  # How many times over the amounts can pay the cost.
  def affordable(cost, amounts)
    cost.map { |key, needed| (amounts[key] / needed).floor }.min
  end

  def spend(cost, amounts, times: 1)
    cost.each { |key, needed| amounts[key] -= needed * times }
  end

  def starting
    keys = RESOURCES + Commonwealth::Building.all.map(&:key)
    keys.index_with { quantities.fetch(it.to_s, 0) }
  end

  def producers
    Commonwealth::Building.all.group_by(&:produces).transform_values do |buildings|
      buildings.to_h { [it.key, it.per_second * multiplier(it.key) * arrivals_multiplier(it)] }
    end
  end

  # Technologies that bring settlers faster speed up the buildings that draw them too.
  def arrivals_multiplier(building)
    building.produces == :settlers ? multiplier(:settlers) : 1
  end

  def multiplier(key)
    discovered.reduce(1) { |product, technology| product * technology.multiplies.fetch(key, 1) }
  end
end
