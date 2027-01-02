# A discovery, made once, that multiplies what buildings produce or how fast settlers arrive.
Commonwealth::Technology = Data.define(:key, :name, :year, :effect, :cost, :multiplies, :history) do
  # In the order they can be discovered.
  def self.all
    @all ||= Commonwealth::Era.all.flat_map(&:technologies)
  end

  def self.find(key)
    all.find { it.key == key.to_sym } or raise ActiveRecord::RecordNotFound, "No technology named #{key}"
  end

  def self.from_catalog(key:, multiplies: {}, **attributes)
    new(key: key.to_sym, multiplies:, **attributes)
  end
end
