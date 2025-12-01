# Preview all emails at http://localhost:3000/rails/mailers/purchase_mailer
class PurchaseMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/purchase_mailer/purchase_confirmation
  def purchase_confirmation
    # Mock data for preview
    user = User.new(name: "Gamer Preview", email: "preview@example.com")
    game = Game.new(title: "Super Preview Game", download_url: "http://example.com/download")
    
    library_entry = LibraryEntry.new(
      user: user, 
      game: game, 
      price_paid: 29.99, 
      purchased_at: Time.current
    )

    PurchaseMailer.purchase_confirmation(library_entry)
  end
end
