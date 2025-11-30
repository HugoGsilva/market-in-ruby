# Service for handling game purchases
# Creates LibraryEntry records with price snapshots and enqueues confirmation emails
class PurchaseService
  # Custom error classes
  class GameNotFoundError < StandardError; end
  class CurrencyMismatchError < StandardError; end

  # Result object for service responses
  class Result
    attr_reader :data, :error_type, :error_message

    def initialize(success:, data: nil, error_type: nil, error_message: nil)
      @success = success
      @data = data
      @error_type = error_type
      @error_message = error_message
    end

    def success?
      @success
    end

    def failure?
      !@success
    end

    def self.success(data)
      new(success: true, data: data)
    end

    def self.failure(error_type, error_message)
      new(success: false, error_type: error_type, error_message: error_message)
    end
  end

  def initialize(user, game, currency: nil)
    @user = user
    @game = game
    @currency = currency # Optional: currency from client request
  end

  def call
    validate_purchase!

    library_entry = LibraryEntry.create!(user: @user, game: @game)
    PurchaseConfirmationJob.perform_later(library_entry.id)

    Result.success(library_entry)
  rescue ActiveRecord::RecordNotUnique
    Result.failure(:conflict, "You already own this game")
  rescue ActiveRecord::RecordInvalid => e
    # Check if it's a duplicate purchase validation error
    if e.message.include?("already owns")
      Result.failure(:conflict, "You already own this game")
    else
      Result.failure(:validation_error, e.message)
    end
  rescue GameNotFoundError => e
    Result.failure(:not_found, e.message)
  rescue CurrencyMismatchError => e
    Result.failure(:validation_error, e.message)
  end

  private

  def validate_purchase!
    # Validate game exists and is published
    raise GameNotFoundError, "Game not found or not available" unless @game&.published?

    # Validate currency matches game currency (prevents currency mismatch attacks)
    if @currency.present? && @currency != @game.currency
      raise CurrencyMismatchError, "Currency mismatch: expected #{@game.currency}, got #{@currency}"
    end
  end
end
