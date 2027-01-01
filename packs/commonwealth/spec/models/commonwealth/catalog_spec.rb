require "rails_helper"

# A misspelled key in the catalog would otherwise only show up when a player reached it.
RSpec.describe Commonwealth, ".catalog" do
  let(:resources) { Commonwealth::Civilization::RESOURCES }
  let(:buildings) { Commonwealth::Building.all.map(&:key) }

  it "has buildings that cost resources and produce a resource or building" do
    Commonwealth::Building.all.each do |building|
      expect(building.cost.keys - resources).to be_empty
      expect(resources + buildings).to include(building.produces)
      expect(building.unlocked_by.keys - buildings).to be_empty
    end
  end

  it "has technologies that cost resources and multiply buildings or settlers" do
    Commonwealth::Technology.all.each do |technology|
      expect(technology.cost.keys - resources).to be_empty
      expect(technology.multiplies.keys - (buildings + [:settlers])).to be_empty
    end
  end

  it "has an image for every resource, building and technology" do
    images = Rails.root.join("packs/commonwealth/app/assets/images/commonwealth")
    keys = resources + buildings + Commonwealth::Technology.all.map(&:key)

    expect(keys.reject { images.join("#{it}.webp").exist? }).to be_empty
  end
end
