# Base controller for API v1 endpoints
# Provides common functionality for all API controllers
module Api
  module V1
    class BaseController < ApplicationController
      # Skip CSRF protection for API requests (using JWT instead)
      skip_before_action :verify_authenticity_token, raise: false

      # Include concerns for common functionality
      include Pundit::Authorization
      include ErrorHandler

      private

      # Current user from JWT authentication (set by middleware)
      def current_user
        @current_user ||= request.env["current_user"]
      end

      # Check if user is authenticated
      def authenticate_user!
        render_error(401, "Unauthorized", "Authentication required") unless current_user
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
