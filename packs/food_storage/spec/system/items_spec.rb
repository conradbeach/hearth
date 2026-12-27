require "rails_helper"

RSpec.describe "Managing items" do
  it "adds several items in a row with save and add another" do
    create(:food, name: "Rice")
    sign_in_as(create(:user))

    click_on "Add Item"
    fill_in "Food", with: "Rice"
    find("[role=option]", text: "Rice").click
    fill_in "Description", with: "White Rice"
    fill_in "Amount", with: "32.4"
    fill_in "Expires on", with: "2054-01-01"
    click_on "Save and add another"

    expect(page).to have_content("White Rice was added.")
    expect(page).to have_field("Description", with: "White Rice")
    fill_in "Amount", with: "5.4"
    click_on "Create Item"

    expect(page).to have_content("White Rice was added.")
    expect(FoodStorage::Item.pluck(:description, :amount)).to contain_exactly(["White Rice", 32.4], ["White Rice", 5.4])
  end

  it "copies an existing item and edits the copy" do
    original = create(:item, description: "Hard White", amount: 45, expires_on: Date.new(2039, 1, 1))
    sign_in_as(create(:user))

    visit madmin_food_storage_items_path
    click_on "Copy and edit"
    fill_in "Expires on", with: "2042-01-01"
    click_on "Create Item"

    expect(page).to have_content("Hard White was added.")
    expect(original.reload.expires_on).to eq(Date.new(2039, 1, 1))
    expect(FoodStorage::Item.where.not(id: original.id).sole).to have_attributes(amount: 45,
      expires_on: Date.new(2042, 1, 1))
  end

  it "deletes an item from its food's page and stays there" do
    food = create(:food)
    create(:item, food:, description: "Hard Red")
    create(:item, food:, description: "Hard White")
    sign_in_as(create(:user))

    visit madmin_food_storage_food_path(food)
    within("tr tr", text: "Hard Red") { accept_confirm("Delete Hard Red?") { click_on "Delete" } }

    expect(page).to have_content("1 item deleted.")
    expect(page).to have_current_path(madmin_food_storage_food_path(food))
    expect(page).to have_no_link("Hard Red")
    expect(page).to have_link("Hard White")
  end

  it "deletes several selected items at once" do
    food = create(:food)
    ["Hard Red", "Hard White", "Bread Flour"].each { create(:item, food:, description: it) }
    sign_in_as(create(:user))

    visit madmin_food_storage_food_path(food)
    expect(page).to have_button("Delete selected", disabled: true)
    check "Select all"
    expect(page).to have_button("Delete selected (3)")
    uncheck "Select Bread Flour"
    accept_confirm("Delete the selected items?") { click_on "Delete selected (2)" }

    expect(page).to have_content("2 items deleted.")
    expect(FoodStorage::Item.pluck(:description)).to eq(["Bread Flour"])
  end
end
