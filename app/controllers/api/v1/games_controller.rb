# Games controller for CRUD operations
# GET /api/v1/games - List published games
# GET /api/v1/games/:id - Show game details
# POST /api/v1/games - Create game (developer only)
# PATCH /api/v1/games/:id - Update game (developer owner only)
# DELETE /api/v1/games/:id - Unpublish game (admin only)
module Api
  module V1
    class GamesController < BaseController
      # Index and show do not require authentication (but benefit from it)
      skip_before_action :authenticate_user!, only: [ :index, :show ], raise: false
      before_action :authenticate_user!, only: [ :create, :update, :destroy ]

      # GET /api/v1/games
      def index
        # TODO: Implement in Task 23
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # GET /api/v1/games/:id
      def show
        # TODO: Implement in Task 23
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # POST /api/v1/games
      def create
        # TODO: Implement in Task 23
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # PATCH /api/v1/games/:id
      def update
        # TODO: Implement in Task 23
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # DELETE /api/v1/games/:id
      def destroy
        # TODO: Implement in Task 23
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      private

      def max_per_page
        100 # Games can have higher per_page limit
      end
    end
  end
end
