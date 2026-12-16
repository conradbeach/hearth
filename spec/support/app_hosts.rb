# A pack's specs reach its app at the app's host, as a browser would.
RSpec.configure do |config|
  config.define_derived_metadata(file_path: %r{/packs/\w+/}) do |metadata|
    metadata[:app] ||= metadata[:file_path][%r{/packs/(\w+)/}, 1].to_sym
  end

  config.before(type: :request) do |example|
    host! App.find(example.metadata[:app]).host if example.metadata[:app]
  end

  config.before(type: :system) do |example|
    Capybara.app_host = "http://#{App.find(example.metadata[:app]).host}" if example.metadata[:app]
  end

  config.after(type: :system) do
    Capybara.app_host = nil
  end
end
