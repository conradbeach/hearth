# A civilization that grows from a few farms in 1607, whether or not anyone is watching it.
module Commonwealth
  def self.table_name_prefix = "commonwealth_"

  # Params, partials, and route names leave out the namespace: a civilization's params are `civilization`.
  def self.use_relative_model_naming? = true

  # The game's content, from packs/commonwealth/config/catalog/<name>.yml.
  def self.catalog(name)
    YAML.safe_load_file(Rails.root.join("packs/commonwealth/config/catalog/#{name}.yml"), symbolize_names: true)
  end
end
