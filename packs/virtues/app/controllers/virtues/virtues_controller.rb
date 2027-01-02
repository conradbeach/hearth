class Virtues::VirtuesController < ApplicationController
  before_action :set_virtue, only: [:edit, :update]

  def index
    @active = Current.user.virtues.active
    @retired = Current.user.virtues.retired
  end

  def new
    @virtue = Current.user.virtues.new
  end

  def edit; end

  def create
    @virtue = Current.user.virtues.new(virtue_params)

    if @virtue.save
      redirect_to virtues_path
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @virtue.update(virtue_params)
      redirect_to virtues_path
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_virtue
    @virtue = Current.user.virtues.find(params.expect(:id))
  end

  def virtue_params
    params.expect(virtue: [:name, :question])
  end
end
