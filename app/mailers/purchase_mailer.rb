# Mailer for purchase-related emails
# Sends confirmation emails when users purchase games
class PurchaseMailer < ApplicationMailer
  # Sends purchase confirmation email to user
  # Includes game details, download link, and price paid
  #
  # @param library_entry [LibraryEntry] The purchase record
  def purchase_confirmation(library_entry)
    @library_entry = library_entry
    @user = library_entry.user
    @game = library_entry.game
    @download_url = @game.download_url
    @purchased_at = library_entry.purchased_at
    @price_paid = library_entry.price_paid

    mail(
      to: @user.email,
      subject: "Confirmação de Compra - #{@game.title}"
    )
  end
end
