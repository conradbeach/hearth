# A chapter of the civilization's history, with its own material, buildings, technologies and events, all from one
# catalog file. Discovering its last technology completes it and opens the next.
Commonwealth::Era = Data.define(:key, :name, :material, :opening, :buildings, :technologies, :events) do
  # In the order they're played.
  def self.all
    @all ||= Commonwealth.catalog.map { from_catalog(**it) }
  end

  def self.first = all[0]
  def self.last = all[-1]

  def self.from_catalog(buildings:, technologies:, events:, **attributes)
    new(
      **attributes, key: attributes[:key].to_sym, material: attributes[:material].to_sym,
      buildings: buildings.map { Commonwealth::Building.from_catalog(**it) },
      technologies: technologies.map { Commonwealth::Technology.from_catalog(**it) },
      events: events.map { Commonwealth::Event.new(**it) }
    )
  end

  # 0 for the first era, 1 for the second, and so on.
  def position
    self.class.all.index(self)
  end

  # What's always in view while the era is played.
  def resources
    [:settlers, :food, material, :knowledge]
  end

  def half_discovered?(discovered)
    technologies.intersection(discovered).size * 2 >= technologies.size
  end
end
