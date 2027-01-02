require "rails_helper"

RSpec.describe "App hosts" do
  context "when signed in on Reminders' host" do
    before do
      host! "reminders.localhost"
      sign_in
    end

    it "shows the reminders at the root" do
      get "/"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.at("title").text).to eq("Reminders")
    end

    it "doesn't answer Food Storage's pages" do
      get "/madmin"

      expect(response).to have_http_status(:not_found)
    end
  end

  context "when signed in on Food Storage's host" do
    before do
      host! "food-storage.localhost"
      sign_in
    end

    it "sends the root to the dashboard" do
      get "/"

      expect(response).to redirect_to("/madmin")
    end

    it "doesn't answer Reminders' pages" do
      get "/settings"

      expect(response).to have_http_status(:not_found)
    end
  end

  context "when signed in on Commonwealth's host" do
    before do
      host! "commonwealth.localhost"
      sign_in
    end

    it "sends the root to founding a civilization" do
      get "/"

      expect(response).to redirect_to("/civilization/new")
    end
  end

  context "when signed in on Virtues' host" do
    before do
      host! "virtues.localhost"
      sign_in
    end

    it "sends the root to choosing virtues" do
      get "/"

      expect(response).to redirect_to("/virtues")
    end
  end

  context "when Food Storage answers only the tailnet" do
    before do
      allow(Rails.configuration.x).to receive(:tailnet_only_apps).and_return([:food_storage])
      host! "food-storage.localhost"
      sign_in(headers: { "Tailscale-User-Login" => "conrad@example.com" })
    end

    it "shows its pages to a device on the tailnet" do
      get "/madmin", headers: { "Tailscale-User-Login" => "conrad@example.com" }

      expect(response).to have_http_status(:ok)
    end

    it "doesn't answer a request from the internet" do
      get "/madmin"

      expect(response).to have_http_status(:not_found)
    end

    it "doesn't offer sign-in or its manifest to a request from the internet" do
      get "/session/new"
      expect(response).to have_http_status(:not_found)

      get "/manifest.json"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "the manifest" do
    it "describes the app whose host it's asked for" do
      host! "food-storage.localhost"

      get "/manifest.json"

      expect(response.parsed_body).to include("name" => "Food Storage", "start_url" => "/madmin")
    end
  end
end
