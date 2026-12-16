require "rails_helper"

RSpec.describe "Push delivery completions" do
  describe "POST /push_deliveries/:receipt_token/completion" do
    it "marks the notification's reminder done, without signing in" do
      user = create(:reminder_settings, note_folders: ["Tabitha"]).user
      reminder = create(:reminder, note_path: "Tabitha/Errands.md", notified_at: 1.minute.ago)
      delivery = PushDelivery.create!(push_subscription: create(:push_subscription, user:), title: "Call the dentist",
        reminder:)

      post push_delivery_completion_path(delivery.receipt_token)

      expect(response).to have_http_status(:no_content)
      expect(reminder.reload.completed_at).to be_present
      expect(user.completions.sole.text).to eq(reminder.text)
    end

    context "when the reminder repeats" do
      it "moves it to its next occurrence only once, however often Done is tapped" do
        travel_to Time.zone.parse("2026-10-19 19:01")
        user = create(:reminder_settings, note_folders: ["Tabitha"]).user
        reminder = create(:reminder, note_path: "Tabitha/Errands.md", directive: "every monday and thursday at 7pm",
          line: "Run (@every monday and thursday at 7pm)",
          remind_at: Time.zone.parse("2026-10-19 19:00"), notified_at: Time.zone.parse("2026-10-19 19:00"))
        delivery = PushDelivery.create!(push_subscription: create(:push_subscription, user:), title: "Run", reminder:)

        2.times { post push_delivery_completion_path(delivery.receipt_token) }

        expect(reminder.reload).to have_attributes(remind_at: Time.zone.parse("2026-10-22 19:00"), notified_at: nil,
          completed_at: nil)
      end
    end

    context "when the reminder was already marked done, maybe from another device" do
      it "succeeds, leaving it done once" do
        user = create(:reminder_settings, note_folders: ["Tabitha"]).user
        reminder = create(:reminder, note_path: "Tabitha/Errands.md", notified_at: 1.minute.ago)
        delivery = PushDelivery.create!(push_subscription: create(:push_subscription, user:), title: "Call the dentist",
          reminder:)
        post push_delivery_completion_path(delivery.receipt_token)

        post push_delivery_completion_path(delivery.receipt_token)

        expect(response).to have_http_status(:no_content)
        expect(user.completions.count).to eq(1)
      end
    end

    context "when the reminder is no longer in the recipient's folders" do
      it "leaves it undone" do
        user = create(:reminder_settings, note_folders: ["Tabitha"]).user
        reminder = create(:reminder, note_path: "Conrad/Errands.md", notified_at: 1.minute.ago)
        delivery = PushDelivery.create!(push_subscription: create(:push_subscription, user:),
          title: "Call the dentist", reminder:)

        post push_delivery_completion_path(delivery.receipt_token)

        expect(response).to have_http_status(:not_found)
        expect(reminder.reload.completed_at).to be_nil
      end
    end

    context "when the notification wasn't for a reminder" do
      it "is not found" do
        delivery = PushDelivery.create!(push_subscription: create(:push_subscription),
          title: "Test notification from Reminders")

        post push_delivery_completion_path(delivery.receipt_token)

        expect(response).to have_http_status(:not_found)
      end
    end

    context "with an unknown token" do
      it "is not found" do
        post push_delivery_completion_path("not-a-token")

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
