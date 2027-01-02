require "rails_helper"

RSpec.describe Virtues::Report do
  let(:user) { create(:user) }

  before { travel_to Time.zone.local(2027, 6, 30, 21) }

  def virtue(name, scores: [])
    create(:virtue, user:, name:).tap do |virtue|
      scores.each_with_index { |score, days_ago| rate(virtue, score, days_ago.days.ago) }
    end
  end

  def rate(virtue, score, day)
    create(:virtue_rating, virtue:, score:, rated_on: day)
  end

  describe "#average" do
    it "averages every virtue's ratings, leaving out days with no opportunity" do
      virtue("Calm", scores: [3, 4, nil])
      virtue("Service", scores: [nil, 1])

      # (3 + 4 + 1) / 3 = 2.67
      expect(described_class.new(user).average).to eq(2.7)
    end

    it "covers the last 60 days, today included" do
      calm = virtue("Calm", scores: [5])
      rate(calm, 2, Date.new(2027, 5, 2)) # the 60th day
      rate(calm, 1, Date.new(2027, 5, 1))

      expect(described_class.new(user).average).to eq(3.5)
    end

    it "leaves out retired virtues and other people's" do
      virtue("Calm", scores: [4])
      virtue("Silence", scores: [1]).retire
      create(:virtue_rating, score: 1)

      expect(described_class.new(user).average).to eq(4)
    end

    context "when nothing has been rated" do
      it "is nil" do
        virtue("Calm", scores: [nil])

        expect(described_class.new(user).average).to be_nil
      end
    end
  end

  describe "#change" do
    it "compares the last 30 days with the 30 before" do
      calm = virtue("Calm")
      rate(calm, 4, Date.new(2027, 6, 30))
      rate(calm, 5, Date.new(2027, 6, 1)) # the 30th day
      (25..30).each { rate(calm, 3, Date.new(2027, 5, it)) }
      rate(calm, 2, Date.new(2027, 5, 31))

      # 4.5 now. Before, (6 * 3 + 2) / 7 = 2.86, which rounds to 2.9.
      expect(described_class.new(user).change).to eq(1.6)
    end

    context "with fewer than 7 earlier check-ins" do
      it "is nil" do
        calm = virtue("Calm", scores: [4])
        service = virtue("Service")
        (25..30).each do |day|
          rate(calm, 3, Date.new(2027, 5, day))
          rate(service, 3, Date.new(2027, 5, day))
        end

        expect(described_class.new(user).change).to be_nil
      end
    end
  end

  describe "the strongest and weakest virtues" do
    it "are the two with the highest averages, and the two with the lowest, weakest first" do
      virtue("Calm", scores: [3, 2])
      virtue("Grace", scores: [1])
      virtue("Charity", scores: [5])
      virtue("Honesty", scores: [4, 5])
      virtue("Service", scores: [3])
      virtue("Gratitude")

      report = described_class.new(user)

      expect(report.strongest.map { [it.virtue.name, it.average] }).to eq([["Charity", 5], ["Honesty", 4.5]])
      expect(report.weakest.map { [it.virtue.name, it.average] }).to eq([["Grace", 1], ["Calm", 2.5]])
    end

    context "with only three rated virtues" do
      it "doesn't list any as both" do
        virtue("Calm", scores: [3])
        virtue("Grace", scores: [2])
        virtue("Charity", scores: [5])

        report = described_class.new(user)

        expect(report.strongest.map { it.virtue.name }).to eq(["Charity", "Calm"])
        expect(report.weakest.map { it.virtue.name }).to eq(["Grace"])
      end
    end
  end
end
