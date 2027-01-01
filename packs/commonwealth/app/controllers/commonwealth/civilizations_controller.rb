class Commonwealth::CivilizationsController < ApplicationController
  include Commonwealth::CivilizationScoped

  skip_before_action :set_civilization, only: [:new, :create]
  before_action :redirect_to_existing, only: [:new, :create]

  def show
    @gains = @civilization.welcome_back
    @amounts = @civilization.amounts
    @stages = @civilization.reveal_stages
  end

  def new
    @civilization = Commonwealth::Civilization.new
  end

  def create
    @civilization = Commonwealth::Civilization.new(user: Current.user, **params.expect(civilization: [:name]))

    if @civilization.save
      redirect_to commonwealth_root_path
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def redirect_to_existing
    redirect_to commonwealth_root_path if Current.user.civilization
  end
end
