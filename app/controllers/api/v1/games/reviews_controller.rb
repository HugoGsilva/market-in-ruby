# Nested reviews controller for game-specific review operations
# GET /api/v1/games/:game_id/reviews - List reviews for a game
# POST /api/v1/games/:game_id/reviews - Create review for a game
module Api
  module V1
    module Games
      class ReviewsController < BaseController
        # Index does not require authentication
        skip_before_action :authenticate_user!, only: [ :index ], raise: false
        before_action :authenticate_user!, only: [ :create ]

        # GET /api/v1/games/:game_id/reviews
        def index
          # TODO: Implement in Task 25
          render json: { message: "Not implemented yet" }, status: :not_implemented
        end

        # POST /api/v1/games/:game_id/reviews
        def create
          # TODO: Implement in Task 25
          render json: { message: "Not implemented yet" }, status: :not_implemented
        end

        private

        def max_per_page
          50 # Reviews have different per_page limit
        end
      end
    end
  end
end
