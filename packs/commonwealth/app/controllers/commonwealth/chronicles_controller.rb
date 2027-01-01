class Commonwealth::ChroniclesController < ApplicationController
  include Commonwealth::CivilizationScoped

  def show
    @entries = @civilization.chronicle
  end
end
