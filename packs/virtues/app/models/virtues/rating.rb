# How someone did on a virtue on one day. Without a score, the day gave no opportunity to practice it.
class Virtues::Rating < ApplicationRecord
  LABELS = { 1 => "Bad", 2 => "Poor", 3 => "Good", 4 => "Very good", 5 => "Excellent" }.freeze

  belongs_to :virtue, class_name: "Virtues::Virtue"

  normalizes :note, with: ->(note) { note.strip.presence }

  validates :score, inclusion: { in: LABELS.keys }, allow_nil: true

  scope :scored, -> { where.not(score: nil) }
  scope :noted, -> { where.not(note: nil) }
  scope :newest_first, lambda {
    includes(:virtue).references(:virtue).order(rated_on: :desc).merge(Virtues::Virtue.order(:position))
  }

  def label
    score ? LABELS[score] : "No opportunity"
  end
end
