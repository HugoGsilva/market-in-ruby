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
      before_action :set_genre, only: [ :show, :update, :destroy ]

      # GET /api/v1/genres
      # Lists all genres
      def index
        genres = Genre.all
        render json: GenreBlueprint.render(genres), status: :ok
      end

      # GET /api/v1/genres/:id
      # Shows a specific genre
      def show
        render json: GenreBlueprint.render(@genre), status: :ok
      end

      # POST /api/v1/genres
      # Creates a new genre (admin only)
      def create
        authorize Genre
        genre = Genre.new(genre_params)

        if genre.save
          render json: GenreBlueprint.render(genre), status: :created
        else
          if genre.errors[:name].any? { |e| e.include?("taken") || e.include?("already") }
            render_error(409, "Conflict", "Genre with this name already exists")
          else
            render_error(422, "Unprocessable Entity", "Validation failed", genre.errors.full_messages)
          end
        end
      end

      # PATCH /api/v1/genres/:id
      # Updates a genre (admin only)
      def update
        authorize @genre

        if @genre.update(genre_params)
          render json: GenreBlueprint.render(@genre), status: :ok
        else
          render_error(422, "Unprocessable Entity", "Validation failed", @genre.errors.full_messages)
        end
      end

      # DELETE /api/v1/genres/:id
      # Deletes a genre (admin only)
      # Returns 422 if genre has associated games
      def destroy
        authorize @genre

        if @genre.destroy
          render json: { message: "Genre deleted successfully" }, status: :ok
        else
          render_error(422, "Unprocessable Entity", "Cannot delete genre", @genre.errors.full_messages)
        end
      end

      private

      def set_genre
        @genre = Genre.find(params[:id])
      end

      def genre_params
        params.require(:genre).permit(:name, :description)
      end
    end
  end
end
