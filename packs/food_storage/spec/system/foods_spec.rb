require "rails_helper"

RSpec.describe "Managing foods" do
  it "accepts a package price with cents" do
    food = create(:food, package_price: 8)
    sign_in_as(create(:user))

    visit edit_madmin_food_storage_food_path(food)
    fill_in "Package price", with: "7.67"
    click_on "Update Food"

    expect(page).to have_content("$7.67")
    expect(food.reload.package_price).to eq(7.67)
  end
end
