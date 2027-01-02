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

  # What the era's resources and buildings have gained since the civilization was last seen, or nothing if that was only
  # a moment ago. Seeing it starts the next absence.
  def welcome_back
    now = Time.current
    away_since = seen_at
    update!(seen_at: now)
    return {} if now - away_since < AWAY_AFTER

    gains_between(away_since, now)
  end

  private

  def gains_between(from, to)
    before, after = [from, to].map { amounts(at: it) }
    (era.resources + era.buildings.map(&:key))
      .index_with { after[it].floor - before[it].floor }
      .select { |_, gained| gained.positive? }
  end
end
