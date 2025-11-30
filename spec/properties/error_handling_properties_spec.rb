# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe "Error Handling", type: :controller do
  # Helper to create resources
  def create_user(role: :gamer, email: nil)
    User.create!(
      name: "User #{SecureRandom.hex(4)}",
      email: email || "user_#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      role: role
    )
  end

  def create_game_with_deps(title:, published: true)
    developer = create_user(role: :developer)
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

  describe Api::V1::GamesController, type: :controller do
    describe "404 Not Found" do
      it "returns 404 with proper format when resource not found" do
        property_of {
          invalid_id = Rantly { range(900000, 999999) }
          invalid_id
        }.check(10) do |invalid_id|
          get :show, params: { id: invalid_id }, format: :json

          expect(response).to have_http_status(:not_found)
          json = JSON.parse(response.body)

          # Verify error response structure
          expect(json["status"]).to eq(404)
          expect(json["error"]).to eq("Not Found")
          expect(json["message"]).to be_present
        end
      end
    end

    describe "403 Forbidden" do
      it "returns 403 with proper format when not authorized" do
        game, developer, genre = create_game_with_deps(title: "ForbiddenGame_#{SecureRandom.hex(4)}", published: false)

        # Regular gamer trying to view unpublished game
        gamer = create_user(role: :gamer)
        request.env["current_user"] = gamer

        get :show, params: { id: game.id }, format: :json

        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(403)
        expect(json["error"]).to eq("Forbidden")
        expect(json["message"]).to be_present

        # Cleanup
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    describe "422 Unprocessable Entity" do
      it "returns 422 with details when validation fails" do
        developer = create_user(role: :developer)
        genre = Genre.create!(name: "ValGenre_#{SecureRandom.hex(4)}", description: "Test")

        request.env["current_user"] = developer

        # Missing required fields
        post :create, params: { game: { title: "", price_cents: -100 } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(422)
        expect(json["error"]).to eq("Unprocessable Entity")
        expect(json["message"]).to be_present
        expect(json["details"]).to be_an(Array)

        # Cleanup
        developer.delete
        genre.delete
      end
    end
  end

  describe Api::V1::GenresController, type: :controller do
    describe "401 Unauthorized" do
      it "returns 401 with proper format when not authenticated" do
        request.env["current_user"] = nil

        post :create, params: { genre: { name: "Test", description: "Test" } }, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(401)
        expect(json["error"]).to eq("Unauthorized")
        expect(json["message"]).to eq("Authentication required")
      end
    end

    describe "409 Conflict" do
      it "returns 409 with proper format when resource already exists" do
        admin = create_user(role: :admin)
        existing_genre = Genre.create!(name: "UniqueGenre_#{SecureRandom.hex(4)}", description: "Existing")

        request.env["current_user"] = admin

        # Try to create genre with same name
        post :create, params: { genre: { name: existing_genre.name, description: "Duplicate" } }, format: :json

        expect(response).to have_http_status(:conflict)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(409)
        expect(json["error"]).to eq("Conflict")
        expect(json["message"]).to be_present

        # Cleanup
        existing_genre.delete
        admin.delete
      end
    end
  end

  describe Api::V1::LibraryEntriesController, type: :controller do
    describe "409 Conflict for duplicate purchase" do
      it "returns 409 when trying to purchase already owned game" do
        game, developer, genre = create_game_with_deps(title: "DupPurchase_#{SecureRandom.hex(4)}")
        gamer = create_user(role: :gamer)

        # First purchase
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)

        request.env["current_user"] = gamer

        # Try duplicate purchase
        post :create, params: { game_id: game.id }, format: :json

        expect(response).to have_http_status(:conflict)
        json = JSON.parse(response.body)

        expect(json["status"]).to eq(409)
        expect(json["error"]).to eq("Conflict")

        # Cleanup
        LibraryEntry.where(user: gamer).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end
  end

  describe "Error response format consistency" do
    controller(Api::V1::GamesController) do
      # Anonymous controller for testing
    end

    it "always includes status, error, and message fields" do
      property_of {
        error_type = Rantly { choose(:not_found, :forbidden, :unauthorized) }
        error_type
      }.check(15) do |error_type|
        case error_type
        when :not_found
          get :show, params: { id: 999999 }, format: :json
          expected_status = 404
        when :forbidden
          game, dev, genre = create_game_with_deps(title: "ErrTest_#{SecureRandom.hex(4)}", published: false)
          gamer = create_user(role: :gamer)
          request.env["current_user"] = gamer
          get :show, params: { id: game.id }, format: :json
          expected_status = 403
          game.delete
          dev.delete
          genre.delete
          gamer.delete
        when :unauthorized
          request.env["current_user"] = nil
          post :create, params: { game: { title: "Test" } }, format: :json
          expected_status = 401
        end

        json = JSON.parse(response.body)

        # All error responses must have these fields
        expect(json).to have_key("status")
        expect(json).to have_key("error")
        expect(json).to have_key("message")

        # Status should match HTTP response code
        expect(json["status"]).to eq(expected_status)

        # Error should be a non-empty string
        expect(json["error"]).to be_a(String)
        expect(json["error"]).not_to be_empty

        # Message should be a non-empty string
        expect(json["message"]).to be_a(String)
        expect(json["message"]).not_to be_empty
      end
    end
  end
end
