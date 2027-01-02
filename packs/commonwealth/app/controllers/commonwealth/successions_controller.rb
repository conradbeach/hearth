# Ends a finished civilization and founds the one that follows it.
class Commonwealth::SuccessionsController < ApplicationController
  include Commonwealth::CivilizationScoped

  def create
    succeeded = @civilization.succeed(name: params.expect(:name))

    redirect_to commonwealth_root_path, alert: ("You can't found a new civilization yet." unless succeeded)
  end
end
