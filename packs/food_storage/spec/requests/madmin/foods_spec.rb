require "rails_helper"

RSpec.describe "Admin foods" do
  before { sign_in }

  describe "GET /madmin/foods" do
    it "lists foods" do
      create(:food, name: "Wheat")

      get madmin_food_storage_foods_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Wheat")
    end

    it "links each food's name to the food and offers to edit or delete it" do
      food = create(:food, name: "Wheat")

      get madmin_food_storage_foods_path

      row = response.parsed_body.at_css("tbody tr")
      expect(row.at_css("td.name a")["href"]).to eq(madmin_food_storage_food_path(food))
      expect(row.at_css("td.actions").text.squish).to eq("Edit Delete")
    end

    it "sorts by the column whose heading was clicked" do
      create(:food, name: "Rice", target_months: 3)
      create(:food, name: "Wheat", target_months: 12)
      get madmin_food_storage_foods_path
      heading = response.parsed_body.css("th a").find { it.text.strip == "Target months" }

      get heading["href"]

      names = response.parsed_body.css("td.name").map { it.text.strip }
      expect(names).to eq(["Wheat", "Rice"])
    end

    it "lists every food on one page" do
      create_list(:food, 21)

      get madmin_food_storage_foods_path

      expect(response.parsed_body.css("td.name").size).to eq(21)
      expect(response.parsed_body.css(".pagination")).to be_empty
    end
  end

  describe "GET /madmin/foods/:id" do
    it "shows the package price in dollars" do
      food = create(:food, package_price: 8.5)

      get madmin_food_storage_food_path(food)

      expect(response.parsed_body.text).to include("$8.50")
    end

    it "shows its items in a table with the items index's columns and actions, except food" do
      food = create(:food, name: "Wheat")
      create(:item, food:, description: "Hard Red", amount: 45, expires_on: Date.new(2048, 1, 1))

      get madmin_food_storage_food_path(food)

      items_table = response.parsed_body.css("table table")
      expect(items_table.css("th").map { it.text.strip }).to eq(["", "Description", "Amount", "Expires on", ""])
      expect(items_table.css("tbody td").map { it.text.squish })
        .to eq(["", "Hard Red", "45.0", "January 1, 2048", "Edit Copy and edit Delete"])
    end

    it "lists its items soonest expiring first, with undated items last" do
      food = create(:food)
      create(:item, food:, description: "Hard Red", expires_on: Date.new(2048, 1, 1))
      create(:item, food:, description: "Hard White", expires_on: nil)
      create(:item, food:, description: "Bread Flour", expires_on: Date.new(2030, 6, 1))

      get madmin_food_storage_food_path(food)

      descriptions = response.parsed_body.css("table table td.name").map { it.text.strip }
      expect(descriptions).to eq(["Bread Flour", "Hard Red", "Hard White"])
    end

    it "links each item's description to the item" do
      item = create(:item, description: "Hard Red")

      get madmin_food_storage_food_path(item.food)

      link = response.parsed_body.at_css("table table td.name a")
      expect(link.text).to eq("Hard Red")
      expect(link["href"]).to eq(madmin_food_storage_item_path(item))
    end

    context "when an item has no description" do
      it "links the food's name to the item" do
        item = create(:item, food: create(:food, name: "Yeast"), description: "")

        get madmin_food_storage_food_path(item.food)

        expect(response.parsed_body.at_css("table table td.name a").text).to eq("Yeast")
      end
    end

    context "when the page of items is past the last one" do
      it "shows the last page" do
        item = create(:item, description: "Hard Red")

        get madmin_food_storage_food_path(item.food, items_page: 2)

        expect(response.parsed_body.css("table table td.name").map { it.text.strip }).to eq(["Hard Red"])
      end
    end

    it "shows its notes with their formatting" do
      food = create(:food, name: "Yeast", notes: "<div>Keeps <strong>10 years</strong> in the freezer.</div>")

      get madmin_food_storage_food_path(food)

      notes = response.parsed_body.at_css(".trix-content")
      expect(notes.text.squish).to eq("Keeps 10 years in the freezer.")
      expect(notes.at_css("strong").text).to eq("10 years")
    end
  end

  describe "GET /madmin/foods/new" do
    it "shows the form" do
      get new_madmin_food_storage_food_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /madmin/foods" do
    context "with valid attributes" do
      it "creates the food" do
        category = create(:category)

        post madmin_food_storage_foods_path, params: {
          food: { name: "Rice", category_id: category.id, unit: "lbs", yearly_amount_per_person: "65" },
        }

        expect(FoodStorage::Food.last).to have_attributes(name: "Rice", category:, yearly_amount_per_person: 65)
        expect(response).to redirect_to(madmin_food_storage_food_path(FoodStorage::Food.last))
      end
    end

    context "without a name" do
      it "re-renders the form with errors" do
        post madmin_food_storage_foods_path, params: { food: { name: "", category_id: create(:category).id } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Name can&#39;t be blank")
      end
    end
  end

  describe "GET /madmin/foods/:id/edit" do
    it "shows the form" do
      get edit_madmin_food_storage_food_path(create(:food))

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /madmin/foods/:id" do
    it "updates the food" do
      food = create(:food)

      patch madmin_food_storage_food_path(food), params: { food: { package_price: "7.67", target_months: "3" } }

      expect(food.reload).to have_attributes(package_price: 7.67, target_months: 3)
    end

    it "saves notes" do
      food = create(:food)

      patch madmin_food_storage_food_path(food), params: { food: { notes: "Keeps 10 years in the freezer." } }

      expect(food.reload.notes.to_plain_text).to eq("Keeps 10 years in the freezer.")
    end

    context "when the target months aren't a positive number" do
      it "rejects the change" do
        food = create(:food)

        patch madmin_food_storage_food_path(food), params: { food: { target_months: "0" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(food.reload.target_months).to eq(12)
      end
    end
  end

  describe "DELETE /madmin/foods/:id" do
    context "when the food has no items" do
      it "deletes the food" do
        food = create(:food)

        delete madmin_food_storage_food_path(food)

        expect(FoodStorage::Food).to_not exist(food.id)
      end
    end

    context "when the food has items" do
      it "keeps the food and explains why" do
        food = create(:food)
        create(:item, food:)

        delete madmin_food_storage_food_path(food)

        expect(FoodStorage::Food).to exist(food.id)
        expect(flash[:alert]).to eq("Cannot delete record because dependent items exist")
      end
    end
  end

  describe "DELETE /madmin/foods/destroy_selected" do
    it "deletes the foods without items and explains why the others were kept" do
      category = create(:category)
      rice = create(:food, category:, name: "Rice")
      wheat = create(:food, category:, name: "Wheat")
      create(:item, food: wheat)

      delete destroy_selected_madmin_food_storage_foods_path, params: { ids: [rice.id, wheat.id] },
        headers: { referer: madmin_food_storage_category_url(category) }

      expect(FoodStorage::Food.all).to eq([wheat])
      expect(response).to redirect_to(madmin_food_storage_category_path(category))
      expect(flash[:notice]).to eq("1 food deleted.")
      expect(flash[:alert]).to eq("Wheat: Cannot delete record because dependent items exist.")
    end
  end
end
