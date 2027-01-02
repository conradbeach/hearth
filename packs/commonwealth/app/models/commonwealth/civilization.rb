# A user's civilization: what it had at its last change and what it has discovered. What it has now is worked out from
# those (see Commonwealth::Growth), so nothing runs while nobody's playing.
class Commonwealth::Civilization < ApplicationRecord
  include Aging
  include Visiting

  RESOURCES = [:settlers, :food, *Commonwealth::Era.all.map(&:material), :knowledge].freeze
  STARTING = { settlers: 20, food: 100 }.freeze
  SETTLERS_PER_SECOND = 0.1

  belongs_to :user

  attribute :quantities, default: -> { STARTING }

  validates :name, presence: true

  before_create { self.quantities_at = self.seen_at = Time.current }

  def amounts(at: Time.current)
    growth.amounts(at - quantities_at)
  end

  def growth
    settlers = SETTLERS_PER_SECOND * multipliers[:settlers] * legacy
    Commonwealth::Growth.new(starting:, producers:, constants: { settlers: })
  end

  # Builds one, a quarter of what's affordable, or all of it. Returns how many were built.
  def build(building, portion: "one")
    change do |amounts|
      next 0 unless buildings.include?(building) && building.unlocked?(amounts)

      affordable = building.affordable(amounts)
      count = { "one" => [affordable, 1].min, "quarter" => affordable / 4, "all" => affordable }.fetch(portion)
      spend(building.total_price(count, amounts), amounts)
      amounts[building.key] += count
      count
    end
  end

  # Returns whether the technology was discovered.
  def discover(technology)
    change do |amounts|
      next false unless available_technologies.include?(technology)
      next false if technology.cost.any? { |key, needed| amounts[key] < needed }

      spend(technology.cost, amounts)
      self.discoveries += [technology.key.to_s]
      true
    end
  end

  # Starts over from nothing under a new name, once every era is complete. Each civilization finished makes the ones
  # after it gather resources faster.
  def succeed(name:)
    with_lock do
      next false unless complete?

      now = Time.current
      update(name:, predecessors: predecessors + 1, quantities: STARTING, discoveries: [], seen_stage: 1,
        quantities_at: now, seen_at: now)
    end
  end

  # How many times over its resources come in: twice after one finished civilization, three times after two.
  def legacy
    predecessors + 1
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

  def spend(cost, amounts)
    cost.each { |key, needed| amounts[key] = [amounts[key] - needed, 0].max }
  end

  def starting
    keys = RESOURCES + Commonwealth::Building.all.map(&:key)
    keys.index_with { quantities.fetch(it.to_s, 0) }
  end

  def producers
    multipliers = self.multipliers
    Commonwealth::Building.all.group_by(&:produces).transform_values do |buildings|
      buildings.to_h { [it.key, it.per_second * multiplier(it, multipliers)] }
    end
  end

  # Technologies that bring settlers faster speed up the buildings that draw them too.
  def multiplier(building, multipliers)
    multiplier = multipliers[building.key]
    multiplier *= multipliers[:settlers] if building.produces == :settlers
    multiplier *= legacy if RESOURCES.include?(building.produces)
    multiplier
  end

  def multipliers
    discovered.each_with_object(Hash.new(1)) do |technology, multipliers|
      technology.multiplies.each { |key, times| multipliers[key] *= times }
    end
  end
end
