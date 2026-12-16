require "rails_helper"

RSpec.describe ReminderSettings do
  describe "note folder normalization" do
    it "drops surrounding slashes, spaces, blank lines, and duplicates" do
      settings = build(:reminder_settings, note_folders: [" /Tabitha/ ", "", "Family/Errands", "Tabitha"])

      expect(settings.note_folders).to eq(["Tabitha", "Family/Errands"])
    end
  end

  describe "reminders note normalization" do
    it "drops a leading slash and surrounding spaces, and adds a missing .md" do
      expect(build(:reminder_settings, reminders_note: " /Tabitha/Inbox ").reminders_note).to eq("Tabitha/Inbox.md")
    end

    it "treats a blank note as none" do
      expect(build(:reminder_settings, reminders_note: " ").reminders_note).to be_nil
    end
  end

  describe "reminders note validation" do
    context "when the note isn't in one of the user's folders" do
      it "is invalid" do
        settings = build(:reminder_settings, note_folders: ["Tabitha"], reminders_note: "Conrad/Inbox.md")

        expect(settings).to_not be_valid
        expect(settings.errors[:reminders_note]).to include("must be in one of your folders, outside the ignored ones")
      end
    end

    context "when the note's path climbs out of the user's folder" do
      it "is invalid" do
        settings = build(:reminder_settings, note_folders: ["Tabitha"], reminders_note: "Tabitha/../../outside.md")

        expect(settings).to_not be_valid
        expect(settings.errors[:reminders_note]).to include("must be in one of your folders, outside the ignored ones")
      end
    end

    context "when the note is in one of the user's ignored folders" do
      it "is invalid" do
        settings = build(:reminder_settings, note_folders: ["Conrad"], ignored_folders: ["Conrad/Clippings"],
          reminders_note: "Conrad/Clippings/Inbox.md")

        expect(settings).to_not be_valid
      end
    end

    context "when the note is in one of the user's folders, in any case" do
      it "is valid" do
        expect(build(:reminder_settings, note_folders: ["Tabitha"],
          reminders_note: "tabitha/Home/Inbox.md")).to be_valid
      end
    end
  end
end
