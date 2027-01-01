# A user's civilization in Commonwealth, once they've founded one.
module User::Governing
  extend ActiveSupport::Concern

  included do
    has_one :civilization, class_name: "Commonwealth::Civilization", dependent: :destroy
  end
end
