require "rails_helper"

RSpec.describe "Settings" do
  describe "GET /settings" do
    it "shows the user's folders, one per line, ready to edit" do
      sign_in create(:reminder_settings, note_folders: ["Tabitha", "Family"]).user

      get settings_path

      expect(response.parsed_body.at_css("#folders textarea").text.strip).to eq("Tabitha\nFamily")
    end
  end

  describe "PATCH /settings" do
    it "saves the folders and ignored folders, one per line, and the overdue hours for the signed-in user" do
      user = sign_in create(:reminder_settings, note_folders: ["Old"]).user

      patch settings_path, params: {
        reminder_settings: { note_folders: "Tabitha\r\n/Family/Errands/\r\n", ignored_folders: "Tabitha/Clippings\r\n",
                             overdue_after_hours: "6" },
      }

      expect(response).to redirect_to(settings_path)
      expect(user.reload.reminder_settings).to have_attributes(note_folders: ["Tabitha", "Family/Errands"],
        ignored_folders: ["Tabitha/Clippings"], overdue_after_hours: 6)
    end

    context "when the user has never saved Reminders settings" do
      it "starts from the defaults and saves them" do
        user = sign_in create(:user)

        patch settings_path, params: { reminder_settings: { note_folders: "Tabitha" } }

        expect(user.reload.reminder_settings).to have_attributes(persisted?: true, note_folders: ["Tabitha"],
          overdue_after_hours: 24)
      end
    end

    context "when the overdue hours are negative" do
      it "shows the error and saves nothing" do
        user = sign_in create(:reminder_settings, overdue_after_hours: 24).user

        patch settings_path, params: { reminder_settings: { note_folders: "Tabitha", overdue_after_hours: "-1" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body.at_css("#errors").text)
          .to include("Overdue after hours must be greater than or equal to 0")
        expect(user.reload.reminder_settings.overdue_after_hours).to eq(24)
      end
    end
  end

  describe "POST /api_token" do
    it "replaces the user's API token" do
      user = sign_in create(:reminder_settings).user
      old_token = user.reminder_settings.api_token

      post api_token_path

      expect(response).to redirect_to(settings_path(anchor: "api-token"))
      new_token = user.reload.reminder_settings.api_token
      expect(new_token).to be_present
      expect(new_token).to_not eq(old_token)
    end
  end
end
