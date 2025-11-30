# Base controller for API v1 endpoints
# Provides common functionality for all API controllers
module Api
  module V1
    class BaseController < ApplicationController
      # Skip CSRF protection for API requests (using JWT instead)
      skip_before_action :verify_authenticity_token, raise: false

      # Include Pundit for authorization
      include Pundit::Authorization

      # Rescue from common errors with JSON responses
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
      rescue_from ActiveRecord::RecordNotUnique, with: :conflict
      rescue_from Pundit::NotAuthorizedError, with: :forbidden
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      # Current user from JWT authentication (set by middleware)
      def current_user
        @current_user ||= request.env["current_user"]
      end

      # Check if user is authenticated
      def authenticate_user!
        render_error(401, "Unauthorized", "Authentication required") unless current_user
      end

      # Error response helpers
      def render_error(status, error, message, details = nil)
        response = {
          status: status,
          error: error,
          message: message
        }
        response[:details] = details if details
        render json: response, status: status
      end

      def not_found(exception)
        render_error(404, "Not Found", exception.message)
      end

      def unprocessable_entity(exception)
        render_error(422, "Unprocessable Entity", exception.message, exception.record&.errors&.full_messages)
      end

      def conflict(exception)
        render_error(409, "Conflict", "Resource already exists")
      end

      def forbidden(exception)
        render_error(403, "Forbidden", "You are not authorized to perform this action")
      end

      def bad_request(exception)
        render_error(400, "Bad Request", exception.message)
      end

      # Pagination helpers
      def pagination_params
        {
          page: params[:page] || 1,
          per_page: [ params[:per_page].to_i, max_per_page ].min.clamp(1, max_per_page)
        }
      end

      def max_per_page
        20 # Default, can be overridden in specific controllers
      end

      def pagination_meta(collection)
        {
          current_page: collection.current_page,
          total_pages: collection.total_pages,
          total_count: collection.total_count,
          per_page: collection.limit_value
        }
      end
    end
  end
end
