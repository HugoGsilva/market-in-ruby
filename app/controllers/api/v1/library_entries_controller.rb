# Library entries controller for user's game library
# GET /api/v1/library_entries - List user's owned games
# POST /api/v1/library_entries - Purchase a game
module Api
  module V1
    class LibraryEntriesController < BaseController
      before_action :authenticate_user!

      # GET /api/v1/library_entries
      # Lists user's owned games with download URLs
      def index
        entries = current_user.library_entries.includes(game: [ :genre, :developer ])

        render json: LibraryEntryBlueprint.render(entries), status: :ok
      end

      # POST /api/v1/library_entries
      # Purchases a game using PurchaseService
      # Request body: { game_id: 1, currency: "USD" }
      def create
        game = Game.find_by(id: purchase_params[:game_id])

        unless game
          return render_error(404, "Not Found", "Game not found")
        end

        result = PurchaseService.new(
          current_user,
          game,
          currency: purchase_params[:currency]
        ).call

        if result.success?
          render json: LibraryEntryBlueprint.render(result.data), status: :created
        else
          case result.error_type
          when :conflict
            render_error(409, "Conflict", result.error_message)
          when :not_found
            render_error(404, "Not Found", result.error_message)
          else
            render_error(422, "Unprocessable Entity", result.error_message)
          end
        end
      end

      private

      def purchase_params
        if params[:library_entry].present?
          params.require(:library_entry).permit(:game_id, :currency)
        else
          params.permit(:game_id, :currency)
        end
      end
    end
  end
end
