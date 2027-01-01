# Something settlers build. It makes a resource or founds another building, for as long as it stands.
Commonwealth::Building = Data.define(:key, :name, :description, :produces, :per_second, :cost, :unlocked_by) do
  def self.all
    @all ||= Commonwealth.catalog(:buildings).map { new(**it, key: it[:key].to_sym, produces: it[:produces].to_sym) }
  end

  def self.find(key)
    all.find { it.key == key.to_sym } or raise ActiveRecord::RecordNotFound, "No building named #{key}"
  end

  def unlocked?(amounts)
    unlocked_by.all? { |key, needed| amounts[key] >= needed }
  end
end
