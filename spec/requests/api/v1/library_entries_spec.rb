# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Library Entries API", type: :request do
  let(:developer) { User.create!(name: "Dev", email: "dev_#{SecureRandom.hex(4)}@example.com", password: "password123", role: :developer) }
  let(:genre) { Genre.create!(name: "Genre_#{SecureRandom.hex(4)}", description: "Test") }
  let(:game) do
    Game.create!(
      title: "Test Game",
      description: "A test game",
      price: Money.new(1999, "USD"),
      download_url: "https://example.com/download",
      developer: developer,
      genre: genre,
      published: true
    )
  end

  path "/api/v1/library_entries" do
    get "List user's owned games" do
      tags "Library"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :Authorization, in: :header, type: :string, required: true

      response "200", "Returns user's library with download URLs" do
        schema type: :object,
               properties: {
                 library_entries: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/LibraryEntry" }
                 }
               }

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["library_entries"].length).to eq(1)
          expect(data["library_entries"].first["game"]["download_url"]).to be_present
        end
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:Authorization) { "Bearer invalid" }

        run_test!
      end
    end

    post "Purchase a game" do
      tags "Library"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :purchase_params, in: :body, schema: {
        type: :object,
        properties: {
          game_id: { type: :integer, description: "ID of the game to purchase" }
        },
        required: %w[game_id]
      }

      response "201", "Game purchased successfully" do
        schema "$ref" => "#/components/schemas/LibraryEntry"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:purchase_params) { { game_id: game.id } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["game"]["id"]).to eq(game.id)
          expect(data["price_paid"]["amount"]).to eq("19.99")
        end
      end

      response "404", "Game not found or unpublished" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:purchase_params) { { game_id: 999999 } }

        run_test!
      end

      response "409", "Game already owned" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:existing_entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:purchase_params) { { game_id: game.id } }

        run_test!
      end
    end
  end
end
