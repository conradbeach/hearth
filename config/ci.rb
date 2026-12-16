# Run using bin/ci

CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Style: Ruby", "bin/rubocop"
  step "Packs: Dependencies between packs", "bundle exec packwerk check"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"

  step "Tests: Prepare database and assets", "env RAILS_ENV=test bin/rails db:test:prepare tailwindcss:build"
  step "Tests: RSpec", "bundle exec rspec"
end
