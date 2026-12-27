Madmin.site_name = "Food Storage"
Madmin.stylesheets << "dashboard" << "record_tables" << "rich_text" << "reference_pages"

Rails.application.config.to_prepare do
  Madmin.menu.before_render do
    add label: "Background Jobs", url: "/jobs", position: 100
  end
end

Madmin.resource_locations << Rails.root.join("packs/food_storage/app/madmin/resources/")
# Madmin's pages share the push notification controller with the other apps.
Madmin.importmap.pin "controllers/push_notifications_controller", to: "controllers/push_notifications_controller.js"
Madmin.importmap.pin "controllers/bulk_select_controller", to: "controllers/bulk_select_controller.js"
Madmin.importmap.pin "controllers/text_only_editor_controller", to: "controllers/text_only_editor_controller.js"
