require "rails_helper"

RSpec.describe "Playing Commonwealth" do
  it "founds a civilization, builds a farm, and grows food while the page is open" do
    sign_in_as create(:user)
    fill_in "What will you call it?", with: "New Haven"
    click_on "Begin"

    expect(page).to have_css("h1", text: "New Haven")
    expect(page).to have_css("#next-building", text: "Next: Woodlot")

    click_on "Build all you can: Farm"

    expect(page).to have_css("#farm .cw-count", exact_text: "10")
    # The farms have made the 5 that woodlots need.
    expect(page).to have_css("#woodlot")
    # All the food went on farms, which grow 2 a second between them.
    expect(page).to have_css("#resource-food small", text: "+2/s")
    expect(page).to have_css("#resource-food strong", text: /\A[2-9]\z/)
  end

  it "counts down to what can't be paid for yet, then lets it be built" do
    sign_in_as create(:civilization, quantities: { settlers: 5, food: 0, farm: 10 }).user

    expect(page).to have_css("#farm .cw-wait", text: /in [1-5]s/)
    expect(page).to have_button("Build one: Farm", disabled: true)

    click_on "Build one: Farm", wait: 8

    expect(page).to have_css("#farm .cw-count", exact_text: "11")
  end

  it "shows that a single meetinghouse brings settlers faster" do
    sign_in_as create(:civilization, quantities: { meetinghouse: 1 }).user

    expect(page).to have_css("#resource-settlers small", text: "+0.11/s")
  end

  it "shows how fast other buildings add to a building" do
    sign_in_as create(:civilization, quantities: { farm: 15, woodlot: 5, village: 60, shipyard: 6, town: 3 }).user

    expect(page).to have_css("#farm small", text: "+0.2/s")
    expect(page).to have_css("#woodlot small", text: "+1.2/min")
    expect(page).to have_css("#village small", text: "+6/hr")
    expect(page).to have_css("#town small", exact_text: "", visible: :all)
  end

  it "discovers a technology and tells its history" do
    sign_in_as create(:civilization, quantities: { knowledge: 50, food: 500 }).user

    click_on "Discover"
    click_on "Discover Three Sisters planting"

    expect(page).to have_css("#discovered", text: "Tisquantum")
    expect(page).to have_no_css("#three_sisters")

    click_on "Chronicle"

    expect(page).to have_css(".cw-chronicle", text: "The first Africans in Virginia")
  end
end
