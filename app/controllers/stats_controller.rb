class StatsController < ApplicationController
  def index
    @reviews_by_rating = Review.group(:rating).count

    @reviews_per_venue = {}
    Review.group(:venue_id).count.each do |venue_id, review_count|
      venue = Venue.find_by(id: venue_id)
      @reviews_per_venue[venue.name] = review_count
    end

    @reviews_per_day = Review.group_by_day(:created_at, last: 30).count

    @signups_per_week = User.group_by_week(:created_at).count

    render({ :template => "stats/index" })
  end
end
