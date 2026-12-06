namespace :import do
  desc "Load the venues in lib/csvs/venues.csv, without deleting anything"
  task venues: :environment do
    csv_path = Rails.root.join("lib", "csvs", "venues.csv")

    CSV.foreach(csv_path, headers: true) do |row|
      venue = Venue.new
      venue.name = row["name"]
      venue.address = row["address"]
      venue.category = row["category"]
      venue.latitude = row["latitude"]
      venue.longitude = row["longitude"]
      venue.save
    end

    puts "There are now #{Venue.count} rows in the venues table."
  end
end
