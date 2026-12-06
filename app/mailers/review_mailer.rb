class ReviewMailer < ApplicationMailer
  def new_review
    @review = params.fetch(:review)
    @venue = @review.venue
    @reviewer = @review.user

    mail(to: @reviewer.email, subject: "Thanks for reviewing #{@venue.name}")
  end
end
