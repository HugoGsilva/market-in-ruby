class ApplicationController < ActionController::API
  # Helper method to access current_user from request environment
  def current_user
    request.env["current_user"]
  end
end
