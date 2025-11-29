# Attributes: user_id, game_id, purchased_at, price_paid_cents,
#             currency_paid, created_at
class LibraryEntry < ApplicationRecord
  # Money handling
  monetize :price_paid_cents, with_model_currency: :currency_paid

  # Associations
  belongs_to :user
  belongs_to :game

  # Validations
  validates :user, presence: true
  validates :game, presence: true
  validates :user_id, uniqueness: { scope: :game_id, message: "already owns this game" }
  validate :game_must_be_published, on: :create
  validate :user_must_be_active, on: :create

  # Callbacks
  before_validation :capture_price_snapshot, on: :create
  before_validation :set_purchased_at, on: :create

  # Make records immutable after creation
  def readonly?
    persisted?
  end

  private

  def capture_price_snapshot
    self.price_paid_cents = game.price_cents
    self.currency_paid = game.currency
  end

  def set_purchased_at
    self.purchased_at = Time.current
  end

  def game_must_be_published
    errors.add(:game, "must be published") unless game&.published?
  end

  def user_must_be_active
    errors.add(:user, "must be active") if user&.discarded?
  end
end
