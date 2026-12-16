namespace :old_apps do
  desc "Copy the Reminders and Food Storage apps' databases into an empty Hearth database, " \
       "e.g. rake old_apps:import[/imports/reminders.sqlite3,/imports/food_storage.sqlite3]"
  task :import, [:reminders, :food_storage] => :environment do |_task, args|
    unless args[:reminders] && args[:food_storage]
      abort "Usage: rake old_apps:import[reminders_database,food_storage_database]"
    end

    OldAppsImport.new(reminders: args[:reminders], food_storage: args[:food_storage]).run
    puts "Imported #{User.count} users, #{Reminder.count} reminders, #{FoodStorage::Item.count} food storage items, " \
         "and #{PushSubscription.count} push subscriptions."
  end
end
