require "rails_helper"

RSpec.describe PushDelivery do
  describe ".deliver" do
    context "when the push service accepts the notification" do
      it "sends the notification payload as urgent and returns true" do
        subscription = create(:push_subscription)
        allow(WebPush).to receive(:payload_send)

        result = described_class.deliver(subscription, title: "Call the dentist", path: "/")

        expect(result).to be(true)
        delivery = described_class.sole
        message = { title: "Call the dentist", options: { data: { path: "/" } }, receipt: delivery.receipt_path }
          .to_json
        expect(WebPush).to have_received(:payload_send)
          .with(hash_including(endpoint: subscription.endpoint, message:, urgency: "high"))
      end

      it "gives a reminder's notification a Done button that marks it done" do
        reminder = create(:reminder)
        allow(WebPush).to receive(:payload_send)

        described_class.deliver(create(:push_subscription), title: "Call the dentist", path: "/", reminder:)

        delivery = described_class.sole
        expect(delivery.reminder).to eq(reminder)
        expect(WebPush).to have_received(:payload_send).with(hash_including(message: a_string_including(
          %("completion":"/push_deliveries/#{delivery.receipt_token}/completion"),
          '"actions":[{"action":"complete","title":"Done"}]',
        )))
      end

      it "records the delivery as accepted, for the device to report receiving" do
        allow(WebPush).to receive(:payload_send)

        described_class.deliver(create(:push_subscription), title: "Call the dentist", path: "/")

        expect(described_class.sole).to have_attributes(title: "Call the dentist", accepted_at: be_present,
          received_at: nil, shown_at: nil)
      end
    end

    context "when the push service fails" do
      it "leaves the delivery unaccepted and returns false" do
        response = instance_double(Net::HTTPServiceUnavailable, body: "")
        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::PushServiceError.new(response, "push.example.com"))

        result = described_class.deliver(create(:push_subscription), title: "Call the dentist", path: "/")

        expect(result).to be(false)
        expect(described_class.sole.accepted_at).to be_nil
      end
    end

    context "when the subscription has expired" do
      it "deletes the subscription along with its deliveries" do
        subscription = create(:push_subscription)
        response = instance_double(Net::HTTPGone, body: "")
        allow(WebPush).to receive(:payload_send)
          .and_raise(WebPush::ExpiredSubscription.new(response, "push.example.com"))

        described_class.deliver(subscription, title: "Call the dentist", path: "/")

        expect(PushSubscription).to_not exist(subscription.id)
        expect(described_class.count).to eq(0)
      end
    end
  end

  describe ".deliver_to_all" do
    it "sends only to the subscriptions for Reminders" do
      user = create(:user)
      reminders = create(:push_subscription, user:, app: "reminders")
      create(:push_subscription, user:, app: "food_storage")
      allow(WebPush).to receive(:payload_send)

      described_class.deliver_to_all(user.push_subscriptions, title: "Call the dentist", path: "/")

      expect(WebPush).to have_received(:payload_send).once.with(hash_including(endpoint: reminders.endpoint))
    end
  end
end
