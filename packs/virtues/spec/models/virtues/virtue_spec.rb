require "rails_helper"

RSpec.describe Virtues::Virtue do
  let(:user) { create(:user) }

  def names
    user.virtues.active.pluck(:name)
  end

  before { ["Calm", "Grace", "Charity"].each { create(:virtue, user:, name: it) } }

  it "lists virtues in the order they were added" do
    expect(names).to eq(["Calm", "Grace", "Charity"])
  end

  describe "#move" do
    it "trades places with the active virtue next to it" do
      user.virtues.find_by(name: "Grace").retire

      user.virtues.find_by(name: "Charity").move("up")
      expect(names).to eq(["Charity", "Calm"])

      user.virtues.find_by(name: "Charity").move("down")
      expect(names).to eq(["Calm", "Charity"])
    end

    it "leaves the first virtue first when it's moved up" do
      user.virtues.find_by(name: "Calm").move("up")

      expect(names).to eq(["Calm", "Grace", "Charity"])
    end
  end

  describe "#restore" do
    it "puts a retired virtue at the end" do
      calm = user.virtues.find_by(name: "Calm")
      calm.retire
      expect(names).to eq(["Grace", "Charity"])

      calm.restore
      expect(names).to eq(["Grace", "Charity", "Calm"])
    end
  end
end
