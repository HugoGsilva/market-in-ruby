require "rails_helper"

RSpec.describe PurchaseMailer, type: :mailer do
  describe "purchase_confirmation" do
    let(:user) { create(:user, email: "gamer@example.com", name: "Gamer One") }
    let(:game) { create(:game, title: "Super Game", price: 19.99) }
    let(:library_entry) { create(:library_entry, user: user, game: game, price_paid: 19.99) }
    let(:mail) { PurchaseMailer.purchase_confirmation(library_entry) }

    it "renders the headers" do
      expect(mail.subject).to eq("Confirmação de Compra - Super Game")
      expect(mail.to).to eq(["gamer@example.com"])
      expect(mail.from).to eq(["from@example.com"]) # Adjust if you have a specific default from
    end

    it "renders the body" do
      expect(mail.body.encoded).to match("Super Game")
      expect(mail.body.encoded).to match("19.99")
      expect(mail.body.encoded).to match("Gamer One")
      expect(mail.body.encoded).to match("Obrigado pela sua compra")
    end
  end
end
