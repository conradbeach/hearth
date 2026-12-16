namespace :inventory do
  desc "Import the original spreadsheet's CSV export, e.g. rake inventory:import[path/to/csv_directory]"
  task :import, [:directory] => :environment do |_task, args|
    abort "Usage: rake inventory:import[path/to/csv_directory]" if args[:directory].blank?

    FoodStorage::InventoryImport.new(args[:directory]).run
    puts "Imported #{FoodStorage::Item.count} items across #{FoodStorage::Food.count} foods, " \
         "#{FoodStorage::Person.count} people, and #{FoodStorage::HouseholdSupply.count} household supplies."
  end
end
