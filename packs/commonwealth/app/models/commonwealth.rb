# A civilization that grows from a few farms in 1607, whether or not anyone is watching it.
module Commonwealth
  def self.table_name_prefix = "commonwealth_"

  # Params, partials, and route names leave out the namespace: a civilization's params are `civilization`.
  def self.use_relative_model_naming? = true

  # The game's content: one file for each era, numbered in the order they're played.
  def self.catalog
    Rails.root.glob("packs/commonwealth/config/catalog/*.yml").sort
      .map { YAML.safe_load_file(it, symbolize_names: true) }
  end
end
