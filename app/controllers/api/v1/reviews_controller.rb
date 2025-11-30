# Reviews controller for standalone review operations
# PATCH /api/v1/reviews/:id - Update review (owner only)
# DELETE /api/v1/reviews/:id - Delete review (owner or admin)
module Api
  module V1
    class ReviewsController < BaseController
      before_action :authenticate_user!

      # PATCH /api/v1/reviews/:id
      def update
        # TODO: Implement in Task 25
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # DELETE /api/v1/reviews/:id
      def destroy
        # TODO: Implement in Task 25
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end
    end
  end
end
