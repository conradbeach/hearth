require "rails_helper"

RSpec.describe Virtues::CheckInReminderJob do
  let(:virtue) { create(:virtue) }

  before do
    allow(WebPush).to receive(:payload_send)
    create(:push_subscription, user: virtue.user, app: "virtues")
  end

  it "reminds someone who hasn't checked in, on the devices that get Virtues' notifications" do
    create(:push_subscription, user: virtue.user, app: "reminders")

    described_class.perform_now

    expect(WebPush).to have_received(:payload_send).once
      .with(hash_including(message: include("Evening check-in"), vapid: hash_including(public_key: "virtues-public")))
  end

  it "reminds someone who has only started" do
    create(:virtue, user: virtue.user, name: "Grace")
    create(:virtue_rating, virtue:)

    described_class.perform_now

    expect(WebPush).to have_received(:payload_send).once
  end

  it "doesn't remind someone who has finished" do
    create(:virtue_rating, virtue:)

    described_class.perform_now

    expect(WebPush).to_not have_received(:payload_send)
  end

  it "doesn't remind someone whose virtues are all retired" do
    virtue.retire

    described_class.perform_now

    expect(WebPush).to_not have_received(:payload_send)
  end
end
