# The virtues a user is working on, in Virtues.
module User::SelfExamining
  extend ActiveSupport::Concern

  included do
    has_many :virtues, class_name: "Virtues::Virtue", dependent: :destroy
  end
end
