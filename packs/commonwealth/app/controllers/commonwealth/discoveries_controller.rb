class Commonwealth::DiscoveriesController < ApplicationController
  include Commonwealth::CivilizationScoped

  def create
    technology = Commonwealth::Technology.find(params.expect(:technology))

    if @civilization.discover(technology)
      redirect_to technologies_path, flash: { discovered: technology.key }
    else
      redirect_to technologies_path, alert: "You can't afford that yet."
    end
  end
end
