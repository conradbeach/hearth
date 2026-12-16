require "rails_helper"

RSpec.describe User::Remindable do
  describe "#reminders" do
    it "returns reminders from notes anywhere inside the user's folders, ignoring case" do
      user = create(:reminder_settings, note_folders: ["Tabitha", "Family"]).user
      create(:reminder, note_path: "Tabitha/Errands.md", line: "Call the dentist (@friday)")
      create(:reminder, note_path: "tabitha/Home/Garden.md", line: "Water the plants (@friday)")
      create(:reminder, note_path: "Family/Trips.md", line: "Book the cabin (@friday)")
      create(:reminder, note_path: "Conrad/Tabitha gift.md", line: "Order flowers (@friday)")
      create(:reminder, note_path: "Tabitha notes.md", line: "Not in the folder (@friday)")

      expect(user.reminders.map(&:text)).to contain_exactly("Call the dentist", "Water the plants", "Book the cabin")
    end

    it "leaves out reminders from notes inside the user's ignored folders" do
      user = create(:reminder_settings, note_folders: ["Conrad"], ignored_folders: ["Conrad/Clippings"]).user
      create(:reminder, note_path: "Conrad/Errands.md", line: "Call the dentist (@friday)")
      create(:reminder, note_path: "Conrad/Clippings/Work/Article.md", line: "Shardul (@shardiban)")

      expect(user.reminders.map(&:text)).to eq(["Call the dentist"])
    end

    it "treats SQL wildcards in folder names literally" do
      user = create(:reminder_settings, note_folders: ["My_Notes"]).user
      create(:reminder, note_path: "MyXNotes/Errands.md")

      expect(user.reminders).to be_empty
    end

    context "when the user has no folders" do
      it "returns no reminders" do
        create(:reminder)

        expect(create(:user).reminders).to be_empty
      end
    end
  end
end
