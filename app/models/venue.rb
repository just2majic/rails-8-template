# == Schema Information
#
# Table name: venues
#
#  id         :bigint           not null, primary key
#  address    :string
#  category   :string
#  latitude   :float
#  longitude  :float
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Venue < ApplicationRecord
  has_many :reviews, dependent: :destroy

  has_rich_text(:description)

  validates :name, presence: true
  validates :address, presence: true
end
