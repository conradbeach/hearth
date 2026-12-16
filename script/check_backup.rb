# Compares the backup bin/check-backup restored with the live database, then deletes it. Fails if the backup is
# damaged, more than a few minutes behind, or missing everything in a table the live database has rows in.
require "sqlite3"

MAX_LAG = 5.minutes
path = Rails.root.join("storage/backup-check.sqlite3")

begin
  restored = SQLite3::Database.new(path.to_s, readonly: true)
  live = ActiveRecord::Base.connection

  integrity = restored.get_first_value("PRAGMA integrity_check")
  puts "Integrity: #{integrity}"

  emptied = ["users", "push_subscriptions", "reminders", "food_storage_items"].select do |table|
    count = "SELECT COUNT(*) FROM #{table}"
    backed_up = restored.get_first_value(count)
    current = live.select_value(count)
    puts "#{table}: #{backed_up} backed up, #{current} live"
    backed_up.zero? && current.positive?
  end

  # Stored in UTC.
  latest = "SELECT MAX(updated_at) FROM reminders"
  backed_up, current = [restored.get_first_value(latest), live.select_value(latest)]
    .map { Time.find_zone("UTC").parse(it.to_s)&.in_time_zone }
  lag = current && backed_up ? current - backed_up : 0
  lag = Float::INFINITY if current && !backed_up
  puts "Latest reminder change: #{backed_up || 'none'} backed up, #{current || 'none'} live"

  abort "Backup check failed" unless integrity == "ok" && lag <= MAX_LAG && emptied.none?
  puts "Backup check passed"
ensure
  restored&.close
  Dir["#{path}*"].each { File.delete(it) }
end
