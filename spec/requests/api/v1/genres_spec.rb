# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Genres API", type: :request do
  path "/api/v1/genres" do
    get "List all genres" do
      tags "Genres"
      produces "application/json"

      response "200", "Returns list of genres" do
        schema type: :array,
               items: { "$ref" => "#/components/schemas/Genre" }

        before do
          Genre.create!(name: "RPG", description: "Role-playing games")
          Genre.create!(name: "FPS", description: "First-person shooters")
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data.length).to eq(2)
        end
      end
    end

    post "Create a new genre (Admin only)" do
      tags "Genres"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :genre_params, in: :body, schema: {
        type: :object,
        properties: {
          genre: {
            type: :object,
            properties: {
              name: { type: :string, example: "RPG" },
              description: { type: :string, example: "Role-playing games" }
            },
            required: %w[name]
          }
        }
      }

      response "201", "Genre created successfully" do
        schema "$ref" => "#/components/schemas/Genre"

        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }
        let(:genre_params) { { genre: { name: "Strategy", description: "Strategy games" } } }

        run_test!
      end

      response "403", "Forbidden - Admin only" do
        schema "$ref" => "#/components/schemas/Error"

        let(:gamer) { User.create!(name: "Gamer", email: "gamer@example.com", password: "password123", role: :gamer) }
        let(:Authorization) { "Bearer #{JwtService.encode(gamer.id, gamer.role)}" }
        let(:genre_params) { { genre: { name: "Test", description: "Test" } } }

        run_test!
      end
    end
  end

  path "/api/v1/genres/{id}" do
    get "Get a specific genre" do
      tags "Genres"
      produces "application/json"

      parameter name: :id, in: :path, type: :integer

      response "200", "Returns the genre" do
        schema "$ref" => "#/components/schemas/Genre"

        let(:genre) { Genre.create!(name: "Adventure", description: "Adventure games") }
        let(:id) { genre.id }

        run_test!
      end

      response "404", "Genre not found" do
        schema "$ref" => "#/components/schemas/Error"

        let(:id) { 999999 }

        run_test!
      end
    end

    patch "Update a genre (Admin only)" do
      tags "Genres"
      consumes "application/json"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true
      parameter name: :genre_params, in: :body, schema: {
        type: :object,
        properties: {
          genre: {
            type: :object,
            properties: {
              name: { type: :string },
              description: { type: :string }
            }
          }
        }
      }

      response "200", "Genre updated successfully" do
        schema "$ref" => "#/components/schemas/Genre"

        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let(:genre) { Genre.create!(name: "Old Name", description: "Old description") }
        let(:id) { genre.id }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }
        let(:genre_params) { { genre: { name: "New Name" } } }

        run_test!
      end
    end

    delete "Delete a genre (Admin only)" do
      tags "Genres"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer
      parameter name: :Authorization, in: :header, type: :string, required: true

      response "200", "Genre deleted successfully" do
        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let(:genre) { Genre.create!(name: "To Delete", description: "Will be deleted") }
        let(:id) { genre.id }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }

        run_test!
      end

      response "422", "Cannot delete genre with games" do
        schema "$ref" => "#/components/schemas/Error"

        let(:admin) { User.create!(name: "Admin", email: "admin@example.com", password: "password123", role: :admin) }
        let(:developer) { User.create!(name: "Dev", email: "dev@example.com", password: "password123", role: :developer) }
        let(:genre) { Genre.create!(name: "Has Games", description: "Has games") }
        let!(:game) do
          Game.create!(
            title: "Test Game",
            description: "Test",
            price: Money.new(1999, "USD"),
            download_url: "https://example.com/game",
            developer: developer,
            genre: genre
          )
        end
        let(:id) { genre.id }
        let(:Authorization) { "Bearer #{JwtService.encode(admin.id, admin.role)}" }

        run_test!
      end
    end
  end
end
