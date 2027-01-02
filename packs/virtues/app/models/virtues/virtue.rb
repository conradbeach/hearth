# A virtue a user is working on. Retiring one takes it out of check-ins and the report but keeps its ratings and notes.
class Virtues::Virtue < ApplicationRecord
  belongs_to :user
  has_many :ratings, class_name: "Virtues::Rating", dependent: :destroy

  validates :name, :question, presence: true

  scope :active, -> { where(retired_at: nil).order(:position) }
  scope :retired, -> { where.not(retired_at: nil).order(:name) }

  before_create :place_last

  def retire
    update!(retired_at: Time.current)
  end

  def restore
    place_last
    update!(retired_at: nil)
  end

  # Trades places with the active virtue before or after it, if there is one.
  def move(direction)
    others = user.virtues.active.to_a
    others.reverse! if direction == "up"
    neighbor = others[others.index(self) + 1] or return

    transaction do
      old_position = position
      update!(position: neighbor.position)
      neighbor.update!(position: old_position)
    end
  end

  private

  def place_last
    self.position = user.virtues.maximum(:position).to_i + 1
  end
end
