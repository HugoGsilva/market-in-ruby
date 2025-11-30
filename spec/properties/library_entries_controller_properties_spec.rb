# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::LibraryEntriesController, type: :controller do
  # Helper to create a game with all dependencies
  def create_game_with_deps(title:, published: true)
    developer = User.create!(
      name: "Developer",
      email: "dev_#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      role: :developer
    )
    genre = Genre.create!(name: "Genre_#{SecureRandom.hex(4)}", description: "Test")
    game = Game.create!(
      title: title,
      description: "Description for #{title}",
      price: Money.new(1999, "USD"),
      download_url: "https://example.com/#{title.parameterize}",
      developer: developer,
      genre: genre,
      published: published
    )
    [ game, developer, genre ]
  end

  describe "GET #index" do
    it "returns user's owned games with download URLs" do
      property_of {
        count = Rantly { range(1, 4) }
        count
      }.check(15) do |count|
        gamer = User.create!(
          name: "Gamer",
          email: "gamer_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )

        games = []
        developers = []
        genres = []
        entries = []

        count.times do |i|
          game, dev, genre = create_game_with_deps(title: "OwnedGame_#{SecureRandom.hex(4)}_#{i}")
          entry = LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
          games << game
          developers << dev
          genres << genre
          entries << entry
        end

        request.env["current_user"] = gamer

        get :index, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json.length).to eq(count)

        # Each entry should have game with download_url
        json.each do |entry_json|
          expect(entry_json["game"]).to be_present
          expect(entry_json["game"]["download_url"]).to be_present
          expect(entry_json["price_paid"]).to be_present
        end

        # Cleanup
        entries.each(&:delete)
        games.each(&:delete)
        developers.each(&:delete)
        genres.each(&:delete)
        gamer.delete
      end
    end

    it "returns empty array for user with no games" do
      gamer = User.create!(
        name: "Gamer",
        email: "gamer_empty_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )

      request.env["current_user"] = gamer

      get :index, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json).to eq([])

      # Cleanup
      gamer.delete
    end

    it "returns 401 when not authenticated" do
      request.env["current_user"] = nil

      get :index, format: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST #create" do
    it "creates purchase for published game" do
      property_of {
        title = "ToPurchase_#{Rantly { sized(8) { string(:alpha) } }}"
        title
      }.check(15) do |title|
        game, developer, genre = create_game_with_deps(title: title)

        gamer = User.create!(
          name: "Gamer",
          email: "gamer_buy_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        request.env["current_user"] = gamer

        expect {
          post :create, params: { game_id: game.id }, format: :json
        }.to change(LibraryEntry, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)

        expect(json["game"]["id"]).to eq(game.id)
        expect(json["game"]["download_url"]).to eq(game.download_url)
        expect(json["price_paid"]["amount"]).to eq(game.price_cents)

        # Cleanup
        LibraryEntry.where(user: gamer).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    it "returns 409 for duplicate purchase" do
      game, developer, genre = create_game_with_deps(title: "DupPurchase_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_dup_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )

      # First purchase - use service to bypass validations and hit unique constraint
      PurchaseService.new(gamer, game).call

      request.env["current_user"] = gamer

      # Try duplicate - should hit unique constraint in database
      post :create, params: { game_id: game.id }, format: :json

      expect(response).to have_http_status(:conflict)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Conflict")
      expect(json["message"]).to include("already own")

      # Cleanup
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "returns 404 for unpublished game" do
      game, developer, genre = create_game_with_deps(title: "Unpub_#{SecureRandom.hex(4)}", published: false)

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_unp_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      post :create, params: { game_id: game.id }, format: :json

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Not Found")

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "returns 404 for non-existent game" do
      gamer = User.create!(
        name: "Gamer",
        email: "gamer_nox_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      post :create, params: { game_id: 999999 }, format: :json

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Not Found")

      # Cleanup
      gamer.delete
    end

    it "returns 401 when not authenticated" do
      game, developer, genre = create_game_with_deps(title: "NoAuth_#{SecureRandom.hex(4)}")
      request.env["current_user"] = nil

      post :create, params: { game_id: game.id }, format: :json

      expect(response).to have_http_status(:unauthorized)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end

    it "returns 422 for currency mismatch" do
      game, developer, genre = create_game_with_deps(title: "CurrMis_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_cur_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      # Game is in USD, try to purchase with EUR
      post :create, params: { game_id: game.id, currency: "EUR" }, format: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["message"]).to include("Currency mismatch")

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "creates library entry with price snapshot" do
      game, developer, genre = create_game_with_deps(title: "Snapshot_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_snap_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      original_price = game.price_cents

      post :create, params: { game_id: game.id }, format: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)

      # Verify price snapshot was captured
      expect(json["price_paid"]["amount"]).to eq(original_price)
      expect(json["price_paid"]["currency"]).to eq(game.currency)

      # Cleanup
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end
  end
end
