class User < ApplicationRecord
  include Discard::Model
  self.discard_column = :deleted_at
  
  has_secure_password
  
  enum :role, { gamer: 0, developer: 1, admin: 2 }
  
  # Associations
  has_many :games, foreign_key: :developer_id, dependent: :restrict_with_error
  has_many :library_entries, dependent: :restrict_with_error
  has_many :owned_games, through: :library_entries, source: :game
  has_many :reviews, dependent: :restrict_with_error
  
  # Validations
  validates :name, presence: true
  validates :email, presence: true, 
                    uniqueness: { conditions: -> { kept } }, 
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { new_record? || password.present? }
  validates :role, presence: true
  
  # Default scope excludes discarded (soft-deleted) users
  default_scope -> { kept }
  
  # Callback to enqueue background job for unpublishing games (avoids HTTP timeout)
  after_discard :enqueue_cleanup_job, if: :developer?
  
  # Returns anonymized name for soft-deleted users
  def anonymized_name
    discarded? ? "Deleted User" : name
  end
  
  # Returns masked email for soft-deleted users
  def masked_email
    discarded? ? "[masked]" : email
  end
  
  # Checks if user owns a specific game
  def owns_game?(game)
    library_entries.exists?(game: game)
  end
  
  private
  
  def enqueue_cleanup_job
    UserCleanupJob.perform_later(id)
  end
end
