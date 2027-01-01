# For pages about the user's civilization. Anyone without one founds it first.
module Commonwealth::CivilizationScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_civilization
  end

  private

  def set_civilization
    @civilization = Current.user.civilization or redirect_to new_civilization_path
  end
end
