# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Reviews API", type: :request do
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

  path "/api/v1/games/{game_id}/reviews" do
    get "List reviews for a game" do
      tags "Reviews"
      produces "application/json"

      parameter name: :game_id, in: :path, type: :integer
      parameter name: :page, in: :query, type: :integer, required: false
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Default: 10, Max: 50"

      response "200", "Returns paginated list of reviews" do
        schema type: :object,
               properties: {
                 reviews: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Review" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        let(:game_id) { game.id }

        before do
          gamer = User.create!(name: "Reviewer", email: "reviewer@example.com", password: "password123", role: :gamer)
          LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
          Review.create!(user: gamer, game: game, rating: 5, content: "Great game!")
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["reviews"].length).to eq(1)
        end
      end
    end

    post "Create a review for a game" do
      tags "Reviews"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :game_id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :review_params, in: :body, schema: {
        type: :object,
        properties: {
          review: {
            type: :object,
            properties: {
              rating: { type: :integer, minimum: 1, maximum: 5, example: 5 },
              content: { type: :string, example: "Great game! Highly recommended." }
            },
            required: %w[rating content]
          }
        }
      }

      response "201", "Review created successfully" do
        schema "$ref" => "#/components/schemas/Review"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:game_id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:review_params) { { review: { rating: 5, content: "Amazing game!" } } }

        run_test!
      end

      response "403", "Forbidden - Must own the game" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:game_id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:review_params) { { review: { rating: 5, content: "Can't review!" } } }

        run_test!
      end

      response "409", "Conflict - Already reviewed" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let!(:existing_review) { Review.create!(user: gamer, game: game, rating: 4, content: "First review") }
        let(:game_id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:review_params) { { review: { rating: 5, content: "Second review" } } }

        run_test!
      end

      response "422", "Validation errors" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:game_id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:review_params) { { review: { rating: 10, content: "Invalid rating" } } }

        run_test!
      end
    end
  end

  path "/api/v1/reviews/{id}" do
    patch "Update a review (Owner only)" do
      tags "Reviews"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :review_params, in: :body, schema: {
        type: :object,
        properties: {
          review: {
            type: :object,
            properties: {
              rating: { type: :integer, minimum: 1, maximum: 5 },
              content: { type: :string }
            }
          }
        }
      }

      response "200", "Review updated successfully" do
        schema "$ref" => "#/components/schemas/Review"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:review) { Review.create!(user: gamer, game: game, rating: 3, content: "Original") }
        let(:id) { review.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:review_params) { { review: { rating: 5, content: "Updated review" } } }

        run_test!
      end

      response "403", "Forbidden - Not the owner" do
        schema "$ref" => "#/components/schemas/Error"

        let(:owner) { User.create!(name: "Owner", email: "owner@example.com", password: "password123", role: :gamer) }
        let(:other) { User.create!(name: "Other", email: "other@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: owner, game: game, price_paid: game.price) }
        let(:review) { Review.create!(user: owner, game: game, rating: 4, content: "Owner's review") }
        let(:id) { review.id }
        let(:Authorization) { "Bearer #{JwtService.encode(other.id, other.role)}" }
        let(:review_params) { { review: { rating: 1 } } }

        run_test!
      end
    end

    delete "Delete a review (Owner or Admin)" do
      tags "Reviews"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true

      response "200", "Review deleted successfully" do
        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:review) { Review.create!(user: gamer, game: game, rating: 4, content: "To delete") }
        let(:id) { review.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }

        run_test!
      end

      response "200", "Admin can delete any review" do
        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let!(:entry) { LibraryEntry.create!(user: gamer, game: game, price_paid: game.price) }
        let(:review) { Review.create!(user: gamer, game: game, rating: 4, content: "User's review") }
        let(:id) { review.id }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }

        run_test!
      end
    end
  end
end
