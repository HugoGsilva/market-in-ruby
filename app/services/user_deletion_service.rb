# Service for handling user soft deletion
# Calls user.discard! which triggers after_discard callback to enqueue UserCleanupJob
# UserCleanupJob handles game unpublishing asynchronously (avoids HTTP timeout)
class UserDeletionService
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

  def initialize(user)
    @user = user
  end

  def call
    @user.discard!
    # after_discard callback enqueues UserCleanupJob for developers
    # This avoids HTTP timeout for developers with many games
    Result.success(@user)
  rescue => e
    Result.failure(:error, e.message)
  end
end
