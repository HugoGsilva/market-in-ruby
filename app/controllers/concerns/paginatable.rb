# frozen_string_literal: true

# Concern for pagination functionality
# Provides helper methods for paginating collections
module Paginatable
  extend ActiveSupport::Concern

  included do
    # Default pagination configuration
    class_attribute :default_page_size, default: 20
    class_attribute :max_page_size, default: 100
  end

  private

  # Build pagination metadata hash
  def pagination_meta(page:, per_page:, total_count:)
    {
      current_page: page,
      per_page: per_page,
      total_count: total_count,
      total_pages: total_count.zero? ? 0 : (total_count.to_f / per_page).ceil
    }
  end

  # Parse and validate pagination parameters
  def parse_pagination_params
    page = [ params[:page].to_i, 1 ].max
    per_page = params[:per_page].present? ? params[:per_page].to_i : default_per_page
    per_page = [ [ per_page, 1 ].max, max_per_page ].min

    { page: page, per_page: per_page }
  end

  # Apply pagination to a collection
  def paginate(collection)
    pagination = parse_pagination_params
    collection.offset((pagination[:page] - 1) * pagination[:per_page]).limit(pagination[:per_page])
  end

  # Default per page - can be overridden in controllers
  def default_per_page
    self.class.default_page_size
  end

  # Max per page - can be overridden in controllers
  def max_per_page
    self.class.max_page_size
  end
end
