# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"

# Each pack's Stimulus controllers load alongside the app's own.
Rails.root.glob("packs/*/app/javascript/controllers").each do |controllers|
  pin_all_from controllers.relative_path_from(Rails.root).to_s, under: "controllers"
end
