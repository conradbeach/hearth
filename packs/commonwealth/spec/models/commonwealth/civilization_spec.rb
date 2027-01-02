require "rails_helper"

RSpec.describe Commonwealth::Civilization do
  before { freeze_time }

  let(:farm) { Commonwealth::Building.find(:farm) }

  describe "#build" do
    context "when it can be afforded" do
      it "pays for the building and adds it" do
        civilization = create(:civilization, quantities: { settlers: 10, food: 100 })

        expect(civilization.build(farm)).to eq(1)

        expect(civilization.reload.amounts).to include(settlers: 9, food: 90, farm: 1)
      end

      it "builds a quarter or all of what's affordable" do
        civilization = create(:civilization, quantities: { settlers: 40, food: 1000 })

        expect(civilization.build(farm, portion: "quarter")).to eq(10)
        expect(civilization.build(farm, portion: "all")).to eq(30)

        expect(civilization.reload.amounts).to include(settlers: 0, food: 600, farm: 40)
      end
    end

    context "when it can't be afforded" do
      it "builds nothing and spends nothing" do
        civilization = create(:civilization, quantities: { settlers: 10, food: 9 })

        expect(civilization.build(farm)).to eq(0)

        expect(civilization.reload.amounts).to include(settlers: 10, food: 9, farm: 0)
      end
    end

    context "when the building is still locked" do
      it "builds nothing" do
        civilization = create(:civilization, quantities: { settlers: 1000, food: 100_000, timber: 100_000 })

        expect(civilization.build(Commonwealth::Building.find(:village))).to eq(0)
      end
    end

    it "spends what has grown since the last change" do
      civilization = create(:civilization, quantities: { settlers: 1, food: 0, farm: 1 })

      travel 100.seconds

      # A farm grows 0.2 food a second, and a settler arrives every 10 seconds.
      expect(civilization.build(farm)).to eq(1)
      expect(civilization.amounts).to include(settlers: 10, food: 10, farm: 2)
    end
  end

  describe "a building whose price grows" do
    let(:meetinghouse) { Commonwealth::Building.find(:meetinghouse) }

    # The first costs 150 settlers and each one 3% more than the last, so two cost 150 + 154.5.
    it "charges more for each one than for the last" do
      civilization = create(:civilization, quantities: { settlers: 304.5, food: 1e9, timber: 1e9, village: 2 })

      freeze_time do
        expect(civilization.build(meetinghouse, portion: "all")).to eq(2)
        expect(civilization.amounts[:settlers]).to be_within(0.001).of(0)
        expect(meetinghouse.price(civilization.amounts)[:settlers]).to be_within(0.001).of(159.135)
      end
    end

    it "can't be built for a little less than its price" do
      civilization = create(:civilization, quantities: { settlers: 304.4, food: 1e9, timber: 1e9, village: 2 })

      freeze_time { expect(civilization.build(meetinghouse, portion: "all")).to eq(1) }
    end
  end

  describe "a building from an era that hasn't been reached" do
    it "can't be built" do
      civilization = create(:civilization, quantities: { settlers: 1e6, food: 1e12, timber: 1e12 })

      expect(civilization.build(Commonwealth::Building.find(:furnace))).to eq(0)
    end
  end

  describe "#discover" do
    let(:three_sisters) { Commonwealth::Technology.find(:three_sisters) }

    context "when it can be afforded" do
      it "pays for the technology and multiplies what it improves from then on" do
        civilization = create(:civilization, quantities: { knowledge: 60, food: 500, farm: 10 })

        expect(civilization.discover(three_sisters)).to be(true)

        expect(civilization.amounts).to include(knowledge: 10, food: 0)
        expect(civilization.amounts(at: 10.seconds.from_now)).to include(food: 40)
        expect(civilization.year).to eq(1621)
      end
    end

    context "when it can't be afforded" do
      it "discovers nothing and spends nothing" do
        civilization = create(:civilization, quantities: { knowledge: 49, food: 500 })

        expect(civilization.discover(three_sisters)).to be(false)

        expect(civilization.reload).to have_attributes(discoveries: [], amounts: include(knowledge: 49, food: 500))
      end
    end

    context "when it has already been discovered" do
      it "doesn't charge for it again" do
        civilization = create(:civilization, quantities: { knowledge: 500, food: 5000 }, discoveries: ["three_sisters"])

        expect(civilization.discover(three_sisters)).to be(false)
        expect(civilization.amounts).to include(knowledge: 500)
      end
    end
  end

  describe "settlers" do
    it "arrive faster with each technology that brings them" do
      civilization = create(:civilization, quantities: { settlers: 0 }, discoveries: ["post_road", "inoculation"])

      # One every 10 seconds, doubled twice.
      expect(civilization.amounts(at: 100.seconds.from_now)[:settlers]).to be_within(0.001).of(40)
    end
  end

  describe "meetinghouses" do
    it "draw settlers, and faster with each technology that brings them" do
      civilization = create(:civilization, quantities: { settlers: 0, meetinghouse: 100 }, discoveries: ["post_road"])

      # Each draws one every 100 seconds, on top of the one that arrives every 10, and the post road doubles both.
      expect(civilization.amounts(at: 100.seconds.from_now)[:settlers]).to be_within(0.001).of(220)
    end
  end

  describe "#available_technologies" do
    it "offers the next three" do
      expect(create(:civilization).available_technologies.map(&:key))
        .to eq([:three_sisters, :printing_press, :ironworks])
    end

    context "when only the era's last technology is left" do
      it "offers it, and discovering it opens the next era" do
        others = Commonwealth::Era.first.technologies[..-2].map { it.key.to_s }
        civilization = create(:civilization, discoveries: others,
          quantities: { knowledge: 1e12, food: 1e12, timber: 1e12 })

        expect(civilization.available_technologies.map(&:key)).to eq([:declaration])
        expect { civilization.discover(Commonwealth::Technology.find(:declaration)) }
          .to change { civilization.era.name }.from("Colonial Era").to("Early Republic")
        expect(civilization).to be_era_opening
        expect(civilization.available_technologies.map(&:key)).to eq([:flour_mill, :constitution, :patent_office])
      end
    end
  end

  describe "#welcome_back" do
    context "when the civilization hasn't been seen for a while" do
      it "returns what was added since it was last seen" do
        civilization = create(:civilization, quantities: { settlers: 0, food: 0, farm: 1 })
        travel 2.minutes
        civilization.welcome_back

        travel 1000.seconds

        expect(civilization.welcome_back).to eq(settlers: 100, food: 200)
        expect(civilization.welcome_back).to eq({})
      end
    end

    context "when it was seen a moment ago" do
      it "returns nothing" do
        civilization = create(:civilization)

        travel 1.minute

        expect(civilization.welcome_back).to eq({})
      end
    end
  end

  describe "#chronicle" do
    it "tells discoveries and events up to the civilization's year, latest first" do
      civilization = create(:civilization, discoveries: ["three_sisters"])

      expect(civilization.chronicle.map(&:name)).to eq(
        ["The harvest feast", "Three Sisters planting", "Plymouth", "The first Africans in Virginia",
         "The first assembly", "Jamestown"],
      )
    end
  end

  describe "#stage" do
    it "follows the settlement from cabins to a port city" do
      stages = [{}, { village: 1 }, { town: 1 }, { town: 10 }].map { create(:civilization, quantities: it).stage }

      expect(stages).to eq([1, 2, 3, 4])
    end

    it "changes as each later era opens, and again halfway through it" do
      colonial, republic = Commonwealth::Era.all[0..1].map { |era| era.technologies.map { it.key.to_s } }
      discoveries = [colonial, colonial + republic.first(3), colonial + republic.first(4), colonial + republic]

      expect(discoveries.map { create(:civilization, discoveries: it).stage }).to eq([5, 5, 6, 7])
    end
  end

  describe "#succeed" do
    let(:everything) { Commonwealth::Technology.all.map { it.key.to_s } }

    context "when every era is complete" do
      it "starts over from nothing, with resources coming in twice as fast" do
        civilization = create(:civilization, discoveries: everything, quantities: { farm: 100 }, seen_stage: 16)

        expect(civilization.succeed(name: "Second Haven")).to be(true)

        expect(civilization.reload).to have_attributes(name: "Second Haven", discoveries: [], year: 1607, seen_stage: 1)
        expect(civilization.amounts).to include(farm: 0, food: 100)
        # One settler every 10 seconds, doubled, on top of the 20 it starts with.
        expect(civilization.amounts(at: civilization.quantities_at + 100)[:settlers]).to be_within(0.001).of(40)
      end
    end

    context "when there's still something to discover" do
      it "changes nothing" do
        civilization = create(:civilization, discoveries: everything[..-2], quantities: { farm: 100 })

        expect(civilization.succeed(name: "Second Haven")).to be(false)
        expect(civilization.reload).to have_attributes(name: "New Haven", predecessors: 0)
      end
    end
  end
end
