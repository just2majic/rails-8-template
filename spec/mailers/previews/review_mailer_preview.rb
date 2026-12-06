class ReviewMailerPreview < ActionMailer::Preview
  def new_review
    ReviewMailer.with(review: Review.first).new_review
  end
end
