# == Schema Information
#
# Table name: reviews
#
#  id         :bigint           not null, primary key
#  body       :text
#  rating     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#  venue_id   :integer
#
class Review < ApplicationRecord
  belongs_to :user
  belongs_to :venue

  validates :rating, inclusion: { in: 1..5 }
end
