# frozen_string_literal: true

# Concern for standardized API error handling
# Provides consistent JSON error responses across all API endpoints
module ErrorHandler
  extend ActiveSupport::Concern

  included do
    # Rescue from common errors with JSON responses
    rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :handle_unprocessable_entity
    rescue_from ActiveRecord::RecordNotUnique, with: :handle_conflict
    rescue_from Pundit::NotAuthorizedError, with: :handle_forbidden
    rescue_from ActionController::ParameterMissing, with: :handle_bad_request
    rescue_from JWT::DecodeError, with: :handle_unauthorized
    rescue_from JWT::ExpiredSignature, with: :handle_unauthorized
  end

  private

  # Render a standardized JSON error response
  # @param status [Integer] HTTP status code
  # @param error [String] Error type (e.g., "Not Found", "Unauthorized")
  # @param message [String] Human-readable error message
  # @param details [Array, Hash, nil] Additional error details
  def render_error(status, error, message, details = nil)
    response = {
      status: status,
      error: error,
      message: message
    }
    response[:details] = details if details.present?
    render json: response, status: status
  end

  # 400 Bad Request - Invalid request parameters
  def handle_bad_request(exception)
    render_error(400, "Bad Request", exception.message)
  end

  # 401 Unauthorized - Authentication required or failed
  def handle_unauthorized(_exception = nil)
    render_error(401, "Unauthorized", "Authentication required")
  end

  # 403 Forbidden - Authenticated but not authorized
  def handle_forbidden(_exception = nil)
    render_error(403, "Forbidden", "You are not authorized to perform this action")
  end

  # 404 Not Found - Resource not found
  def handle_not_found(exception)
    render_error(404, "Not Found", exception.message)
  end

  # 409 Conflict - Resource already exists or state conflict
  def handle_conflict(_exception = nil)
    render_error(409, "Conflict", "Resource already exists")
  end

  # 422 Unprocessable Entity - Validation errors
  def handle_unprocessable_entity(exception)
    details = exception.record&.errors&.full_messages
    render_error(422, "Unprocessable Entity", "Validation failed", details)
  end

  # 429 Too Many Requests - Rate limit exceeded
  def handle_rate_limit_exceeded
    render_error(429, "Too Many Requests", "Rate limit exceeded. Please try again later.")
  end

  # 500 Internal Server Error - Unexpected server error
  def handle_internal_error(exception)
    Rails.logger.error("Internal Server Error: #{exception.message}")
    Rails.logger.error(exception.backtrace&.join("\n"))
    render_error(500, "Internal Server Error", "An unexpected error occurred")
  end
end
