# How far a civilization has come: what it has discovered, and the era and year that puts it in.
module Commonwealth::Civilization::Aging
  FOUNDED_YEAR = 1607

  def discovered
    Commonwealth::Technology.all.select { discoveries.include?(it.key.to_s) }
  end

  # The earliest era with something left to discover, or the last one.
  def era
    Commonwealth::Era.all.find { (it.technologies - discovered).any? } || Commonwealth::Era.last
  end

  # The eras reached so far, latest first.
  def eras
    Commonwealth::Era.all[..era.position].reverse
  end

  # What it knows how to build.
  def buildings
    eras.flat_map(&:buildings)
  end

  # The era's next few undiscovered. Its last comes only after all its others.
  def available_technologies
    *others, last = era.technologies - discovered
    others.any? ? others.first(3) : [last].compact
  end

  # Whether it has nothing left to discover in any era.
  def complete?
    available_technologies.empty?
  end

  # Whether the era has only just opened.
  def era_opening?
    era != Commonwealth::Era.first && !era.technologies.intersect?(discovered)
  end

  def year
    discovered.map(&:year).max || FOUNDED_YEAR
  end

  # What it has discovered and what had really happened by then, latest first.
  def chronicle
    (discovered + Commonwealth::Event.all.select { it.year <= year }).sort_by.with_index { |entry, i| [entry.year, i] }
      .reverse
  end

  # Which picture of the settlement the scene shows. The first era has four, from a few cabins to a port city, and each
  # later one has two: as it opens, and once half of it is discovered.
  def stage
    return first_era_stage if era == Commonwealth::Era.first

    2 + (2 * era.position) + (era.half_discovered?(discovered) ? 2 : 1)
  end

  private

  def first_era_stage
    towns, villages = amounts.values_at(:town, :village)
    return 4 if towns >= 10
    return 3 if towns >= 1

    villages >= 1 ? 2 : 1
  end
end
