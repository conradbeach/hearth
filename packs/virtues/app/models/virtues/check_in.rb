# A user's ratings of their virtues for today, given one virtue at a time.
class Virtues::CheckIn
  attr_reader :virtues

  # Reminds everyone who hasn't finished today's check-in.
  def self.send_reminders
    User.where(id: Virtues::Virtue.active.select(:user_id)).find_each { new(it).remind }
  end

  def initialize(user)
    @user = user
    @virtues = user.virtues.active.to_a
    @rated_ids = Virtues::Rating.where(virtue: @virtues, rated_on: Virtues.today).pluck(:virtue_id)
  end

  def rated?(virtue)
    @rated_ids.include?(virtue.id)
  end

  def complete?
    virtues.all? { rated?(it) }
  end

  # The next virtue to rate: the first unrated one after the given virtue, or else the first one skipped before it.
  def next_virtue(after: nil)
    start = after ? virtues.index(after) + 1 : 0
    virtues.rotate(start).find { !rated?(it) }
  end

  def remind
    return if complete?

    message = {
      title: "Evening check-in",
      options: { body: "How did you do on your virtues today?", data: { path: "/" } },
    }
    @user.push_subscriptions.for_app(:virtues).each { it.push(message) }
  end
end
