# Something that really happened, told in the Chronicle once the civilization reaches its year. Events never change the
# game: nothing is gained from them.
Commonwealth::Event = Data.define(:year, :name, :history) do
  def self.all
    @all ||= Commonwealth::Era.all.flat_map(&:events)
  end
end
