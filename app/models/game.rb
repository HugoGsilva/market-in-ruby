# Attributes: title, description, price_cents, currency, download_url,
#             published, developer_id, genre_id, created_at, updated_at
class Game < ApplicationRecord
  # Money handling
  monetize :price_cents, with_model_currency: :currency

  # Associations
  belongs_to :developer, class_name: 'User'
  belongs_to :genre
  has_many :library_entries, dependent: :restrict_with_error
  has_many :reviews, dependent: :restrict_with_error

  # Validations
  validates :title, presence: true
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :currency, presence: true, inclusion: { in: Money::Currency.all.map(&:iso_code) }
  validates :download_url, presence: true

  # Scopes
  scope :published, -> { where(published: true) }
  scope :unpublished, -> { where(published: false) }

  # Callbacks
  after_initialize :set_defaults, if: :new_record?

  # Unpublish the game (set published to false)
  def unpublish!
    update!(published: false)
  end

  # Check if game is visible to a specific user
  # Published games are visible to everyone
  # Unpublished games are only visible to owners, developers, and admins
  def visible_to?(user)
    return true if published?
    return false if user.nil?
    user.owns_game?(self) || user.id == developer_id || user.admin?
  end

  private

  def set_defaults
    self.published = true if published.nil?
    self.currency ||= 'USD'
  end
end
