# Each pack's JavaScript, images, and stylesheets are served as assets, like the app's own.
Rails.root.glob("packs/*/app/{javascript,assets/images,assets/stylesheets}").each do |path|
  Rails.application.config.assets.paths << path
  Rails.application.config.importmap.cache_sweepers << path if path.basename.to_s == "javascript"
end
