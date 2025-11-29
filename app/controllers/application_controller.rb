class ApplicationController < ActionController::API
  include Pundit::Authorization

  # Helper method to access current_user from request environment
  def current_user
    request.env["current_user"]
  end

  # Pundit uses this method to determine the user for authorization
  def pundit_user
    current_user
  end

  # Handle authorization errors
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    render json: {
      status: 403,
      message: "You are not authorized to perform this action"
    }, status: :forbidden
  end
end
