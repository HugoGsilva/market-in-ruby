# Attributes: rating, content, user_id, game_id, created_at, updated_at
class Review < ApplicationRecord
  # Associations
  # Use unscoped to include soft-deleted users for displaying reviews
  belongs_to :user, -> { unscope(where: :deleted_at) }
  belongs_to :game

  # Validations
  validates :rating, presence: true,
                     numericality: {
                       only_integer: true,
                       greater_than_or_equal_to: 1,
                       less_than_or_equal_to: 5
                     }
  validates :content, presence: true
  validates :user_id, uniqueness: { scope: :game_id, message: "has already reviewed this game" }
  validate :user_must_own_game, on: :create

  # Returns the reviewer's name (anonymized if user is soft-deleted)
  def reviewer_name
    user.anonymized_name
  end

  private

  def user_must_own_game
    unless user&.owns_game?(game)
      errors.add(:base, "You must own this game to review it")
    end
  end
end
