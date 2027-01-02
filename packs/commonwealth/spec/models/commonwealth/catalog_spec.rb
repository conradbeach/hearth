require "rails_helper"

# A misspelled key in the catalog would otherwise only show up when a player reached it.
RSpec.describe Commonwealth, ".catalog" do
  let(:resources) { Commonwealth::Civilization::RESOURCES }
  let(:buildings) { Commonwealth::Building.all.map(&:key) }
  let(:technologies) { Commonwealth::Technology.all.map(&:key) }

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

  it "only asks for materials the civilization has reached" do
    Commonwealth::Era.all.each_with_index do |era, index|
      later = Commonwealth::Era.all.drop(index + 1).map(&:material)
      costs = (era.buildings + era.technologies).flat_map { it.cost.keys }

      expect(costs & later).to be_empty
    end
  end

  it "has technologies in the order of their years" do
    expect(Commonwealth::Technology.all.map(&:year)).to eq(Commonwealth::Technology.all.map(&:year).sort)
  end

  it "has technologies that each cost more knowledge than the one before in their era" do
    Commonwealth::Era.all.each do |era|
      costs = era.technologies.map { it.cost[:knowledge] }

      expect(costs).to eq(costs.uniq.sort), "#{era.name}: #{costs}"
    end
  end

  it "has an image for every resource, building, technology and stage" do
    images = Rails.root.join("packs/commonwealth/app/assets/images/commonwealth")
    last_stage = Commonwealth::Civilization.new(discoveries: technologies.map(&:to_s)).stage
    names = resources + buildings + technologies + (1..last_stage).map { "scene-#{it}" }

    expect(names.tally.select { |_, uses| uses > 1 }).to be_empty
    expect(names.reject { images.join("#{it}.webp").exist? }).to be_empty
  end
end
