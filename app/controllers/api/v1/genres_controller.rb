# Genres controller for CRUD operations
# GET /api/v1/genres - List all genres
# GET /api/v1/genres/:id - Show genre
# POST /api/v1/genres - Create genre (admin only)
# PATCH /api/v1/genres/:id - Update genre (admin only)
# DELETE /api/v1/genres/:id - Delete genre (admin only)
module Api
  module V1
    class GenresController < BaseController
      # Index and show do not require authentication
      skip_before_action :authenticate_user!, only: [ :index, :show ], raise: false
      before_action :authenticate_user!, only: [ :create, :update, :destroy ]

      # GET /api/v1/genres
      def index
        # TODO: Implement in Task 22
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # GET /api/v1/genres/:id
      def show
        # TODO: Implement in Task 22
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # POST /api/v1/genres
      def create
        # TODO: Implement in Task 22
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # PATCH /api/v1/genres/:id
      def update
        # TODO: Implement in Task 22
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end

      # DELETE /api/v1/genres/:id
      def destroy
        # TODO: Implement in Task 22
        render json: { message: "Not implemented yet" }, status: :not_implemented
      end
    end
  end
end
