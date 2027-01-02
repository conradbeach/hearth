# A daily check-in on the virtues someone is working to develop, after Benjamin Franklin's.
module Virtues
  def self.table_name_prefix = "virtues_"

  # Params and route names leave out the namespace: a virtue's params are `virtue`.
  def self.use_relative_model_naming? = true

  # The day being checked in on. It lasts until 4am, so a check-in just after midnight is for the day that's ending.
  def self.today
    Time.current.hour < 4 ? Date.yesterday : Date.current
  end
end
