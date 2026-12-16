# Keeps the real VAPID keys, which sign push notifications, out of failing tests' output.
RSpec.configure do |config|
  config.before do
    allow(Rails.application.credentials).to receive(:vapid).and_return(
      App.all.to_h do |app|
        [app.name, { subject: "mailto:test@example.com", public_key: "#{app}-public", private_key: "#{app}-private" }]
      end,
    )
  end
end
