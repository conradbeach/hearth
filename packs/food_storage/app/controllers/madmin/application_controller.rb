class Madmin::ApplicationController < Madmin::BaseController
  include Authentication
  include CurrentApp
end
