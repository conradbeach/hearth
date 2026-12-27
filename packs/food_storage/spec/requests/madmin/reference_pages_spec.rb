require "rails_helper"

RSpec.describe "Reference pages" do
  before { sign_in }

  describe "GET /madmin/calorie_needs" do
    it "shows the calories for each age, sex, and activity level" do
      get madmin_calorie_needs_path

      males, females = ["#males", "#females"].map do |id|
        response.parsed_body.css("#{id} tbody tr").map { |row| row.css("td").map(&:text) }
      end
      expect(males).to include(["12", "1,800", "2,200", "2,400"], ["76 and up", "2,000", "2,200", "2,400"])
      expect(females).to include(["7", "1,200", "1,600", "1,800"], ["36-40", "1,800", "2,000", "2,200"])
    end

    it "is linked from the People page" do
      get madmin_food_storage_people_path

      expect(response.parsed_body.at_css("a[href='#{madmin_calorie_needs_path}']")).to be_present
    end
  end

  describe "GET /madmin/byu_guide" do
    it "shows the yearly amount, weight, and shelf life of each food" do
      get madmin_byu_guide_path

      rows = response.parsed_body.css("tbody tr").map { |row| row.css("td").map(&:text) }
      expect(rows).to include(["Wheat", "24 #10 cans", "132", "30+"])
    end

    it "is linked from the dashboard" do
      get madmin_root_path

      expect(response.parsed_body.at_css("a[href='#{madmin_byu_guide_path}']")).to be_present
    end
  end
end
