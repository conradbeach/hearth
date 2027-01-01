require "rails_helper"

RSpec.describe Commonwealth::Growth do
  describe "#amounts" do
    it "adds what each producer makes" do
      growth = described_class.new(starting: { food: 10, farm: 3 }, producers: { food: { farm: 2 } })

      expect(growth.amounts(5)).to eq(food: 40, farm: 3)
    end

    it "counts what producers made by other producers add along the way" do
      growth = described_class.new(starting: { food: 0, farm: 1, village: 2, town: 6 },
        producers: { food: { farm: 1 }, farm: { village: 1 }, village: { town: 1 } })

      # Villages: 2 + 6t. Farms: 1 + 2t + 3t². Food: t + t² + t³.
      expect(growth.amounts(10)).to eq(food: 1110, farm: 321, village: 62, town: 6)
    end

    it "adds constant rates" do
      growth = described_class.new(starting: { settlers: 20 }, producers: {}, constants: { settlers: 0.5 })

      expect(growth.amounts(60)).to eq(settlers: 50)
    end
  end
end
