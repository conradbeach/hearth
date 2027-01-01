# What has changed since the user last looked at their civilization, shown to them once.
module Commonwealth::Civilization::Visiting
  # Time away shorter than this isn't worth a summary.
  AWAY_AFTER = 5.minutes

  # The stages the scene shows: the current one, over the last one seen if it has grown since. Seeing it happens once.
  def reveal_stages
    stages = [seen_stage, stage].uniq
    update!(seen_stage: stages.last)
    stages
  end

  # What has been added since the civilization was last seen, or nothing if that was only a moment ago. Seeing it
  # starts the next absence.
  def welcome_back
    now = Time.current
    away_since = seen_at
    update!(seen_at: now)
    return {} if now - away_since < AWAY_AFTER

    before = amounts(at: away_since)
    amounts(at: now).to_h { |key, amount| [key, amount.floor - before[key].floor] }
      .select { |_, gained| gained.positive? }
  end
end
