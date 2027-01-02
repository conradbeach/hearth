require "rails_helper"

RSpec.describe "Checking in" do
  it "rates each virtue in turn, then shows the report" do
    user = create(:user)
    create(:virtue, user:, name: "Calm", question: "Was I a non-anxious presence?")
    create(:virtue, user:, name: "Grace")
    create(:virtue, user:, name: "Service")
    sign_in_as user

    expect(page).to have_css("h1", text: "Calm")
    expect(page).to have_text("Was I a non-anxious presence?")
    fill_in "Note (optional)", with: "Breathed before answering"
    click_on "Very good"

    expect(page).to have_css("h1", text: "Grace")
    click_on "Poor"

    # Leaving partway picks up at the same place.
    expect(page).to have_css("h1", text: "Service")
    visit virtues_root_path
    expect(page).to have_css("h1", text: "Service")
    click_on "No opportunity today"

    expect(page).to have_css("#overall [aria-label='3.0 out of 5']")
    expect(page).to have_css("#strongest li", count: 2)
    expect(page).to have_css("#strongest li:first-child", text: "Calm")

    click_on "Change today's answers"
    expect(page).to have_field("Note (optional)", with: "Breathed before answering")
    expect(page).to have_css("[aria-pressed=true]", text: "Very good")
    click_on "Excellent"

    expect(page).to have_css("#overall [aria-label='3.5 out of 5']")
  end

  it "filters notes by virtue" do
    user = create(:user)
    create(:virtue_rating, virtue: create(:virtue, user:, name: "Calm"), note: "Breathed first")
    create(:virtue_rating, virtue: create(:virtue, user:, name: "Grace"), note: "Let it go")
    sign_in_as user

    click_on "Notes"
    expect(page).to have_css("article", count: 2)
    click_on "Grace"

    expect(page).to have_css("article", count: 1, text: "Let it go")
  end

  it "adds, rewords, reorders, and retires virtues" do
    sign_in_as create(:user)

    [["Calm", "Was I calm?"], ["Grace", "Did I let go?"]].each do |name, question|
      click_on "Add a virtue"
      fill_in "Name", with: name
      fill_in "Question to ask yourself each evening", with: question
      click_on "Save"
      expect(page).to have_css("#active h2", text: name)
    end

    click_on "Move Grace up"
    expect(page).to have_css("#active li:first-child h2", text: "Grace")

    find("#active a", text: "Calm").click
    fill_in "Question to ask yourself each evening", with: "Was I at peace?"
    click_on "Save"
    expect(page).to have_css("#active", text: "Was I at peace?")

    find("#active a", text: "Calm").click
    click_on "Retire"
    expect(page).to have_css("#active li", count: 1)
    click_on "Restore Calm"
    expect(page).to have_css("#active li:last-child h2", text: "Calm")
  end
end
