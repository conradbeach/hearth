# Something that happened in the real colonies, told in the Chronicle once the civilization reaches its year. Events
# never change the game: nothing is gained from them.
Commonwealth::Event = Data.define(:year, :name, :history) do
  def self.all
    @all ||= Commonwealth.catalog(:events).map { new(**it) }
  end
end
