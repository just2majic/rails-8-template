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
    user.email = "#{username}@example.com"
    user.password = "appdev"
    user.save
  end

  20.times do
    username = Faker::Internet.unique.username(specifier: 8)

    user = User.new
    user.username = username
    user.email = "#{username}@example.com"
    user.password = "appdev"
    user.save
  end

  puts "There are now #{User.count} rows in the users table."

  venues = [
    { name: "The Art Institute of Chicago", address: "111 S Michigan Ave, Chicago, IL 60603", category: "Museum" },
    { name: "Field Museum", address: "1400 S DuSable Lake Shore Dr, Chicago, IL 60605", category: "Museum" },
    { name: "Wrigley Field", address: "1060 W Addison St, Chicago, IL 60613", category: "Stadium" },
    { name: "Millennium Park", address: "201 E Randolph St, Chicago, IL 60602", category: "Park" },
    { name: "Lincoln Park Zoo", address: "2001 N Clark St, Chicago, IL 60614", category: "Park" },
    { name: "Navy Pier", address: "600 E Grand Ave, Chicago, IL 60611", category: "Attraction" },
    { name: "Lou Malnati's Pizzeria", address: "439 N Wells St, Chicago, IL 60654", category: "Restaurant" },
    { name: "Portillo's", address: "100 W Ontario St, Chicago, IL 60654", category: "Restaurant" },
    { name: "The Green Mill", address: "4802 N Broadway, Chicago, IL 60640", category: "Bar" },
    { name: "Intelligentsia Coffee", address: "53 E Randolph St, Chicago, IL 60601", category: "Cafe" }
  ]

  venues.each do |attributes|
    venue = Venue.new
    venue.name = attributes.fetch(:name)
    venue.address = attributes.fetch(:address)
    venue.category = attributes.fetch(:category)
    venue.save
  end

  puts "There are now #{Venue.count} rows in the venues table."

  users = User.order(:id)
  venues = Venue.order(:id)

  alice = User.find_by(username: "alice")
  bob = User.find_by(username: "bob")
  art_institute = Venue.find_by(name: "The Art Institute of Chicago")

  review = Review.new
  review.user_id = alice.id
  review.venue_id = art_institute.id
  review.rating = 5
  review.body = "The Impressionist galleries alone are worth the trip."
  review.save

  review = Review.new
  review.user_id = bob.id
  review.venue_id = art_institute.id
  review.rating = 2
  review.body = "Too crowded on a Saturday afternoon."
  review.save

  60.times do
    review = Review.new
    review.user_id = users.sample.id
    review.venue_id = venues.sample.id
    review.rating = rand(1..5)
    review.body = Faker::Restaurant.review
    review.save
  end

  puts "There are now #{Review.count} rows in the reviews table."
end
