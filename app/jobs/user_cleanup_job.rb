class UserCleanupJob < ApplicationJob
  queue_as :default
  
  def perform(user_id)
    user = User.unscoped.find(user_id)
    return unless user.discarded? && user.developer?
    
    # Single SQL query to unpublish all games
    Game.where(developer_id: user_id).update_all(published: false)
  end
end
