# Reviews controller for standalone review operations
# PATCH /api/v1/reviews/:id - Update review (owner only)
# DELETE /api/v1/reviews/:id - Delete review (owner or admin)
module Api
  module V1
    class ReviewsController < BaseController
      before_action :authenticate_user!
      before_action :set_review

      # PATCH /api/v1/reviews/:id
      # Updates a review (owner only)
      def update
        authorize @review

        if @review.update(review_params)
          render json: ReviewBlueprint.render(@review), status: :ok
        else
          render_error(422, "Unprocessable Entity", "Validation failed", @review.errors.full_messages)
        end
      end

      # DELETE /api/v1/reviews/:id
      # Deletes a review (owner or admin)
      def destroy
        authorize @review

        @review.destroy!
        render json: { message: "Review deleted successfully" }, status: :ok
      end

      private

      def set_review
        @review = Review.find(params[:id])
      end

      def review_params
        params.require(:review).permit(:rating, :content)
      end
    end
  end
end
