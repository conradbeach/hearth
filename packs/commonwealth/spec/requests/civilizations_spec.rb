require "rails_helper"

RSpec.describe "Civilizations" do
  context "when signed out" do
    it "asks for sign-in" do
      get commonwealth_root_path

      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "POST /civilization" do
    it "founds the user's civilization" do
      user = sign_in

      post civilization_path, params: { civilization: { name: "New Haven" } }

      expect(response).to redirect_to(commonwealth_root_path)
      expect(user.reload.civilization).to have_attributes(name: "New Haven", year: 1607)
    end

    context "when the user already has one" do
      it "keeps it" do
        user = sign_in create(:civilization, name: "New Haven").user

        post civilization_path, params: { civilization: { name: "Another" } }

        expect(response).to redirect_to(commonwealth_root_path)
        expect(user.reload.civilization.name).to eq("New Haven")
      end
    end

    context "when the name is blank" do
      it "shows the error" do
        sign_in

        post civilization_path, params: { civilization: { name: " " } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Name can&#39;t be blank")
      end
    end
  end

  describe "GET /" do
    context "when the settlement has grown since it was last seen" do
      it "shows the new scene over the old one, and only the new one from then on" do
        sign_in create(:civilization, quantities: { village: 1 }).user

        get commonwealth_root_path
        expect(response.body).to include('id="scene-1"', 'id="scene-2"')

        get commonwealth_root_path
        expect(response.body).to include('id="scene-2"')
        expect(response.body).to_not include('id="scene-1"')
      end
    end

    it "shows what was added while the user was away" do
      freeze_time
      civilization = create(:civilization, quantities: { food: 0, farm: 1 })
      sign_in civilization.user

      travel 1000.seconds
      get commonwealth_root_path

      # 1,000 seconds of one farm's 0.2 food a second.
      food = response.parsed_body.css("#welcome-back li").find { it.text.include?("food") }
      expect(food.at_css("[data-growth-target=number]")["data-value"]).to eq("200")
    end
  end

  describe "POST /succession" do
    it "founds a new civilization once the last is complete" do
      user = sign_in create(:civilization, discoveries: Commonwealth::Technology.all.map { it.key.to_s }).user
      get commonwealth_root_path
      expect(response.body).to include("2 times as fast")

      post succession_path, params: { name: "Second Haven" }

      expect(response).to redirect_to(commonwealth_root_path)
      expect(user.reload.civilization).to have_attributes(name: "Second Haven", year: 1607, predecessors: 1)
    end

    context "when the last isn't complete" do
      it "says so" do
        sign_in create(:civilization).user

        post succession_path, params: { name: "Second Haven" }

        expect(flash[:alert]).to eq("You can't found a new civilization yet.")
      end
    end
  end

  describe "POST /constructions" do
    it "builds for the signed-in user's civilization only" do
      other = create(:civilization)
      civilization = create(:civilization)
      sign_in civilization.user

      post constructions_path, params: { building: "farm", portion: "one" }

      expect(civilization.reload.amounts[:farm]).to eq(1)
      expect(other.reload.amounts[:farm]).to eq(0)
    end

    context "when it can't be afforded" do
      it "says so" do
        sign_in create(:civilization, quantities: { settlers: 0 }).user

        post constructions_path, params: { building: "farm", portion: "one" }

        expect(flash[:alert]).to eq("You can't afford that yet.")
      end
    end
  end

  describe "the manifest" do
    it "describes the installable app" do
      get pwa_manifest_path(format: :json)

      expect(response.parsed_body).to include("name" => "Commonwealth", "start_url" => "/", "display" => "standalone")
    end
  end
end
