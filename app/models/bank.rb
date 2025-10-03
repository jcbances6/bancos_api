class Bank < ApplicationRecord
  has_many :branches, dependent: :destroy
  accepts_nested_attributes_for :branches, allow_destroy: true


  validates :name, presence: true
end
