require "rails_helper"

RSpec.describe "Ratings" do
  describe "PATCH /virtues/:virtue_id/rating" do
    it "counts a check-in before 4am for the day before" do
      virtue = create(:virtue)
      sign_in virtue.user

      travel_to Time.zone.local(2027, 3, 2, 3, 59)
      patch virtue_rating_path(virtue), params: { score: "4", note: "" }
      travel_to Time.zone.local(2027, 3, 2, 4, 0)
      patch virtue_rating_path(virtue), params: { score: "2", note: "" }

      expect(virtue.ratings.order(:rated_on).pluck(:rated_on, :score))
        .to eq([[Date.new(2027, 3, 1), 4], [Date.new(2027, 3, 2), 2]])
    end

    it "goes back to a virtue that was skipped" do
      user = create(:user)
      calm = create(:virtue, user:)
      grace = create(:virtue, user:, name: "Grace")
      sign_in user

      patch virtue_rating_path(grace), params: { score: "4", note: "" }

      expect(response).to redirect_to(edit_virtue_rating_path(calm))
    end

    it "rejects a score that isn't on the scale" do
      virtue = create(:virtue)
      sign_in virtue.user

      patch virtue_rating_path(virtue), params: { score: "6", note: "" }

      expect(response).to have_http_status(:unprocessable_content)
      expect(virtue.ratings).to be_empty
    end

    it "doesn't rate someone else's virtue" do
      virtue = create(:virtue)
      sign_in

      patch virtue_rating_path(virtue), params: { score: "4", note: "" }

      expect(response).to have_http_status(:not_found)
      expect(virtue.ratings).to be_empty
    end
  end
end
