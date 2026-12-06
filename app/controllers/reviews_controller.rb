class ReviewsController < ApplicationController
  def index
    matching_reviews = Review.all

    @list_of_reviews = matching_reviews.order({ :created_at => :desc })

    render({ :template => "review_templates/index" })
  end

  def export
    reviews = Review.order(:id)

    csv_text = CSV.generate do |csv|
      csv << ["id", "user", "venue", "rating", "body", "created_at"]

      reviews.each do |review|
        csv << [review.id, review.user.username, review.venue.name, review.rating, review.body, review.created_at]
      end
    end

    send_data(csv_text, { :filename => "reviews.csv", :type => "text/csv" })
  end

  def show
    the_id = params.fetch("path_id")

    matching_reviews = Review.where({ :id => the_id })

    @the_review = matching_reviews.at(0)

    render({ :template => "review_templates/show" })
  end

  def create
    the_review = Review.new
    the_review.body = params.fetch("body_param")
    the_review.rating = params.fetch("rating_param")
    the_review.user_id = params.fetch("user_id_param")
    the_review.venue_id = params.fetch("venue_id_param")

    if the_review.valid?
      the_review.save

      ReviewMailer.with(review: the_review).new_review.deliver_later

      redirect_to("/reviews", { :notice => "Review created successfully." })
    else
      redirect_to("/reviews", { :alert => the_review.errors.full_messages.to_sentence })
    end
  end

  def update
    the_id = params.fetch("path_id")
    the_review = Review.where({ :id => the_id }).at(0)

    the_review.body = params.fetch("body_param")
    the_review.rating = params.fetch("rating_param")
    the_review.user_id = params.fetch("user_id_param")
    the_review.venue_id = params.fetch("venue_id_param")

    if the_review.valid?
      the_review.save
      redirect_to("/reviews/#{the_review.id}", { :notice => "Review updated successfully." } )
    else
      redirect_to("/reviews/#{the_review.id}", { :alert => the_review.errors.full_messages.to_sentence })
    end
  end

  def destroy
    the_id = params.fetch("path_id")
    the_review = Review.where({ :id => the_id }).at(0)

    the_review.destroy

    redirect_to("/reviews", { :notice => "Review deleted successfully." } )
  end
end
