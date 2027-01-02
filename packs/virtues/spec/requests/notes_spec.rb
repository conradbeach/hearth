require "rails_helper"

RSpec.describe "Notes" do
  describe "GET /notes" do
    it "shows the user's notes, newest first, and nobody else's" do
      virtue = create(:virtue)
      create(:virtue_rating, virtue:, rated_on: Date.new(2027, 1, 5), note: "Kept my temper")
      create(:virtue_rating, virtue:, rated_on: Date.new(2027, 1, 6), note: "Rushed all day")
      create(:virtue_rating, note: "Someone else's")
      sign_in virtue.user

      get notes_path

      expect(response.parsed_body.css("article p").map(&:text)).to eq(["Rushed all day", "Kept my temper"])
    end

    it "can't be filtered by someone else's virtue" do
      virtue = create(:virtue_rating, note: "Someone else's").virtue
      sign_in

      get notes_path(virtue_id: virtue)

      expect(response).to have_http_status(:not_found)
    end
  end
end
