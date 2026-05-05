module Customer
  class BaseController < ApplicationController
    layout "customer"

    before_action :require_login
  end
end
