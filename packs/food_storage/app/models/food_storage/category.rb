class FoodStorage::Category < ApplicationRecord
  has_many :foods, -> { order(:name) }, inverse_of: :category, dependent: :restrict_with_error
  has_rich_text :notes

  validates :name, presence: true, uniqueness: true
end
