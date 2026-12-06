desc "Fill the database tables with some sample data"
task({ sample_data: :environment }) do
  srand(42)

  puts "Sample data task running"

  Review.destroy_all
  Venue.destroy_all
  User.destroy_all

  usernames = ["alice", "bob", "carol", "dave", "eve"]

  usernames.each do |username|
    user = User.new
    user.username = username
    # alice gets your own address (MY_EMAIL in .env) so Resend's test mode can deliver to her
    if username == "alice"
      user.email = ENV.fetch("MY_EMAIL", "alice@example.com")
    else
      user.email = "#{username}@example.com"
    end
    user.password = "appdev"
    user.created_at = Faker::Time.backward(days: 90)
    user.save
  end

  20.times do
    username = Faker::Internet.unique.username(specifier: 8)

    user = User.new
    user.username = username
    user.email = "#{username}@example.com"
    user.password = "appdev"
    user.created_at = Faker::Time.backward(days: 90)
    user.save
  end

  puts "There are now #{User.count} rows in the users table."

  venues_csv_path = Rails.root.join("lib", "csvs", "venues.csv")

  CSV.foreach(venues_csv_path, headers: true) do |row|
    venue = Venue.new
    venue.name = row["name"]
    venue.address = row["address"]
    venue.category = row["category"]
    venue.latitude = row["latitude"]
    venue.longitude = row["longitude"]
    venue.save
  end

  puts "There are now #{Venue.count} rows in the venues table."

  users = User.order(:id)
  venues = Venue.order(:id)

  reviews_csv_path = Rails.root.join("lib", "csvs", "reviews.csv")

  CSV.foreach(reviews_csv_path, headers: true) do |row|
    user = User.find_by(username: row["user"])
    venue = Venue.find_by(name: row["venue"])

    if user.nil?
      puts "Skipping #{row["body"].inspect}: no user named #{row["user"]}"
      next
    end

    if venue.nil?
      puts "Skipping #{row["body"].inspect}: no venue named #{row["venue"]}"
      next
    end

    review = Review.new
    review.user_id = user.id
    review.venue_id = venue.id
    review.rating = row["rating"]
    review.body = row["body"]
    review.created_at = Faker::Time.backward(days: 30)
    review.save
  end

  60.times do
    review = Review.new
    review.user_id = users.sample.id
    review.venue_id = venues.sample.id
    review.rating = rand(1..5)
    review.body = Faker::Restaurant.review
    review.created_at = Faker::Time.backward(days: 30)
    review.save
  end

  puts "There are now #{Review.count} rows in the reviews table."
end
