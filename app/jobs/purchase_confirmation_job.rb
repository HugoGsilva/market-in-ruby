# Background job to send purchase confirmation emails
# Processes asynchronously to avoid blocking purchase response
class PurchaseConfirmationJob < ApplicationJob
  queue_as :default

  def perform(library_entry_id)
    library_entry = LibraryEntry.includes(:user, :game).find(library_entry_id)
    PurchaseMailer.purchase_confirmation(library_entry).deliver_now
  rescue => e
    Rails.logger.error("Failed to send purchase confirmation: #{e.message}")
    # Don't re-raise - email failure shouldn't affect purchase
  end
end
