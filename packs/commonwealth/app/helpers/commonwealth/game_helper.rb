module Commonwealth::GameHelper
  # What the growth controller counts up from.
  def growth_state(civilization)
    { curves: civilization.growth.curves, elapsed: Time.current - civilization.quantities_at }
  end

  # A number for the growth controller to write, so that every amount is rounded and abbreviated the same way.
  def growing_number(amount)
    tag.span(data: { growth_target: "number", value: amount })
  end

  # "farms", or "food" and the other resources as they are.
  def label_for(key)
    Commonwealth::Civilization::RESOURCES.include?(key) ? key.to_s : Commonwealth::Building.find(key).name.pluralize.downcase
  end

  # A tab with a dot when one of its costs can be paid.
  def tab(name, path, icon, costs: nil)
    link_to path, aria: { current: ("page" if current_page?(path)) } do
      dot = tag.span(class: "cw-dot", hidden: true, data: { growth_target: "dot", costs: costs.to_json }) if costs
      safe_join([image_tag("commonwealth/#{icon}.webp", alt: "", width: 28, height: 28), name, dot])
    end
  end
end
