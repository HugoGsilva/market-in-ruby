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
        before_action :set_game

        # GET /api/v1/games/:game_id/reviews
        # Lists all reviews for a game with pagination
        def index
          page = (params[:page] || 1).to_i
          per_page = [ (params[:per_page] || default_per_page).to_i, max_per_page ].min

          reviews = @game.reviews.includes(:user)
          total_count = reviews.count
          reviews = reviews.offset((page - 1) * per_page).limit(per_page)

          render json: {
            reviews: JSON.parse(ReviewBlueprint.render(reviews)),
            meta: {
              current_page: page,
              per_page: per_page,
              total_count: total_count,
              total_pages: (total_count.to_f / per_page).ceil
            }
          }, status: :ok
        end

        # POST /api/v1/games/:game_id/reviews
        # Creates a review for a game (must own the game)
        def create
          review = @game.reviews.build(review_params)
          review.user = current_user

          # Check authorization (user must own game)
          unless current_user.owns_game?(@game)
            return render_error(403, "Forbidden", "You must own this game to review it")
          end

          if review.save
            render json: ReviewBlueprint.render(review), status: :created
          else
            if review.errors[:user_id].any? { |e| e.include?("already reviewed") }
              render_error(409, "Conflict", "You have already reviewed this game")
            else
              render_error(422, "Unprocessable Entity", "Validation failed", review.errors.full_messages)
            end
          end
        end

        private

        def set_game
          @game = Game.find(params[:game_id])
        end

        def review_params
          params.require(:review).permit(:rating, :content)
        end

        def default_per_page
          10 # Reviews default to 10 per page
        end

        def max_per_page
          50 # Reviews max 50 per page
        end
      end
    end
  end
end
