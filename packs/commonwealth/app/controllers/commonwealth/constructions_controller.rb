class Commonwealth::ConstructionsController < ApplicationController
  include Commonwealth::CivilizationScoped

  def create
    building = Commonwealth::Building.find(params.expect(:building))
    built = @civilization.build(building, portion: params.expect(:portion))

    redirect_to commonwealth_root_path, alert: ("You can't afford that yet." if built.zero?)
  end
end
