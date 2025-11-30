# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Games API", type: :request do
  let(:developer) { User.create!(name: "Dev", email: "dev_#{SecureRandom.hex(4)}@example.com", password: "password123", role: :developer) }
  let(:genre) { Genre.create!(name: "Genre_#{SecureRandom.hex(4)}", description: "Test genre") }

  path "/api/v1/games" do
    get "List published games" do
      tags "Games"
      produces "application/json"

      parameter name: :page, in: :query, type: :integer, required: false, description: "Page number (default: 1)"
      parameter name: :per_page, in: :query, type: :integer, required: false, description: "Items per page (default: 20, max: 100)"

      response "200", "Returns paginated list of published games" do
        schema type: :object,
               properties: {
                 games: {
                   type: :array,
                   items: { "$ref" => "#/components/schemas/Game" }
                 },
                 meta: { "$ref" => "#/components/schemas/PaginationMeta" }
               }

        before do
          3.times do |i|
            Game.create!(
              title: "Game #{i}",
              description: "Description #{i}",
              price: Money.new(1999, "USD"),
              download_url: "https://example.com/game#{i}",
              developer: developer,
              genre: genre,
              published: true
            )
          end
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["games"].length).to eq(3)
          expect(data["meta"]["total_count"]).to eq(3)
        end
      end
    end

    post "Create a new game (Developer only)" do
      tags "Games"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :game_params, in: :body, schema: {
        type: :object,
        properties: {
          game: {
            type: :object,
            properties: {
              title: { type: :string, example: "My Awesome Game" },
              description: { type: :string, example: "An amazing indie game" },
              price_cents: { type: :integer, example: 1999 },
              currency: { type: :string, example: "USD" },
              download_url: { type: :string, example: "https://example.com/download" },
              genre_id: { type: :integer },
              published: { type: :boolean, default: true }
            },
            required: %w[title description price_cents currency download_url genre_id]
          }
        }
      }

      response "201", "Game created successfully" do
        schema "$ref" => "#/components/schemas/Game"

        let(:Authorization) { "Bearer #{JwtService.encode(developer.id, developer.role)}" }
        let(:game_params) do
          {
            game: {
              title: "New Game",
              description: "A great game",
              price_cents: 1999,
              currency: "USD",
              download_url: "https://example.com/new",
              genre_id: genre.id
            }
          }
        end

        run_test!
      end

      response "403", "Forbidden - Developer only" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:game_params) { { game: { title: "Test" } } }

        run_test!
      end
    end
  end

  path "/api/v1/games/{id}" do
    get "Get a specific game" do
      tags "Games"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: false,
                description: "Optional - if provided and user owns the game, download_url is included"

      response "200", "Returns the game" do
        schema "$ref" => "#/components/schemas/Game"

        let(:game) do
          Game.create!(
            title: "Test Game",
            description: "Test",
            price: Money.new(1999, "USD"),
            download_url: "https://example.com/test",
            developer: developer,
            genre: genre,
            published: true
          )
        end
        let(:id) { game.id }
        let(:Authorization) { nil }

        run_test!
      end

      response "403", "Forbidden - Unpublished game (non-owner)" do
        schema "$ref" => "#/components/schemas/Error"

        let(:game) do
          Game.create!(
            title: "Unpublished Game",
            description: "Test",
            price: Money.new(1999, "USD"),
            download_url: "https://example.com/test",
            developer: developer,
            genre: genre,
            published: false
          )
        end
        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }

        run_test!
      end
    end

    patch "Update a game (Developer owner only)" do
      tags "Games"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :game_params, in: :body, schema: {
        type: :object,
        properties: {
          game: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              price_cents: { type: :integer },
              published: { type: :boolean }
            }
          }
        }
      }

      response "200", "Game updated successfully" do
        schema "$ref" => "#/components/schemas/Game"

        let(:game) do
          Game.create!(
            title: "Original Title",
            description: "Test",
            price: Money.new(1999, "USD"),
            download_url: "https://example.com/test",
            developer: developer,
            genre: genre
          )
        end
        let(:id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(developer.id, developer.role)}" }
        let(:game_params) { { game: { title: "Updated Title" } } }

        run_test!
      end
    end

    delete "Unpublish a game (Admin only)" do
      tags "Games"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true

      response "200", "Game unpublished successfully" do
        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let(:game) do
          Game.create!(
            title: "To Unpublish",
            description: "Test",
            price: Money.new(1999, "USD"),
            download_url: "https://example.com/test",
            developer: developer,
            genre: genre
          )
        end
        let(:id) { game.id }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }

        run_test! do
          game.reload
          expect(game.published).to be false
        end
      end
    end
  end
end
