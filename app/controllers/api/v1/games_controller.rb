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
      before_action :set_game, only: [ :show, :update, :destroy ]

      # GET /api/v1/games
      # Lists all published games with pagination and eager loading
      def index
        page = (params[:page] || 1).to_i
        per_page = [ (params[:per_page] || default_per_page).to_i, max_per_page ].min

        games = Game.published.includes(:genre, :developer)
        total_count = games.count
        games = games.offset((page - 1) * per_page).limit(per_page)

        render json: {
          games: JSON.parse(GameBlueprint.render(games, current_user: current_user)),
          meta: {
            current_page: page,
            per_page: per_page,
            total_count: total_count,
            total_pages: (total_count.to_f / per_page).ceil
          }
        }, status: :ok
      end

      # GET /api/v1/games/:id
      # Shows a specific game (respects visibility rules)
      def show
        authorize @game

        render json: GameBlueprint.render(@game, current_user: current_user), status: :ok
      end

      # POST /api/v1/games
      # Creates a new game (developer only)
      def create
        authorize Game

        game = Game.new(game_params)
        game.developer = current_user

        if game.save
          render json: GameBlueprint.render(game, current_user: current_user), status: :created
        else
          render_error(422, "Unprocessable Entity", "Validation failed", game.errors.full_messages)
        end
      end

      # PATCH /api/v1/games/:id
      # Updates a game (developer owner or admin only)
      def update
        authorize @game

        if @game.update(game_params)
          render json: GameBlueprint.render(@game, current_user: current_user), status: :ok
        else
          render_error(422, "Unprocessable Entity", "Validation failed", @game.errors.full_messages)
        end
      end

      # DELETE /api/v1/games/:id
      # Unpublishes a game (admin only)
      def destroy
        authorize @game

        @game.unpublish!
        render json: { message: "Game unpublished successfully" }, status: :ok
      end

      private

      def set_game
        @game = Game.find(params[:id])
      end

      def game_params
        params.require(:game).permit(:title, :description, :price_cents, :currency, :download_url, :genre_id, :published)
      end

      def default_per_page
        20 # Games default to 20 per page
      end

      def max_per_page
        100 # Games can have higher per_page limit
      end
    end
  end
end
