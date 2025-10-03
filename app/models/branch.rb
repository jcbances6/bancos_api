class Branch < ApplicationRecord
  belongs_to :bank

  validates :address, :latitude, :longitude, presence: true

  reverse_geocoded_by :latitude, :longitude
end
