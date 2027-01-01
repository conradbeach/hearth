# A discovery, made once, that multiplies what buildings produce or how fast settlers arrive.
Commonwealth::Technology = Data.define(:key, :name, :year, :effect, :cost, :multiplies, :history) do
  # In the order they can be discovered.
  def self.all
    @all ||= Commonwealth.catalog(:technologies).map { new(multiplies: {}, **it, key: it[:key].to_sym) }
  end

  def self.find(key)
    all.find { it.key == key.to_sym } or raise ActiveRecord::RecordNotFound, "No technology named #{key}"
  end
end
