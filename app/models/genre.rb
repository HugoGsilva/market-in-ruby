# Attributes: name, description, created_at, updated_at
class Genre < ApplicationRecord
  # Associations
  # Note: Game model will be implemented in a later task (task 6)
  # The association is defined here but will only work once Game model exists
  has_many :games, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, uniqueness: true

  # Check if genre can be safely deleted (no associated games)
  def can_be_deleted?
    # Return true if Game model doesn't exist yet (during development)
    return true unless Object.const_defined?('Game')

    # Check if there are any associated games
    games.empty?
  rescue NameError
    # If Game model is not loaded, assume no games exist
    true
  end
end
