FactoryBot.define do
  factory :virtue, class: "Virtues::Virtue" do
    user
    name { "Calm" }
    question { "Was I a non-anxious presence?" }
  end

  factory :virtue_rating, class: "Virtues::Rating" do
    virtue
    rated_on { Date.current }
    score { 3 }
  end
end
