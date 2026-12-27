require "rails_helper"

RSpec.describe "Food notes" do
  it "formats notes in an editor without file attachments" do
    food = create(:food, name: "Yeast")
    sign_in_as(create(:user))

    visit edit_madmin_food_storage_food_path(food)
    expect(page).to have_no_button("Attach Files")
    click_on "Bold"
    find("trix-editor").send_keys("10 years in the freezer")
    click_on "Update Food"

    expect(page).to have_css(".trix-content strong", text: "10 years in the freezer")
  end
end
