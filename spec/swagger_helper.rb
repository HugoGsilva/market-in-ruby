# frozen_string_literal: true

require "rails_helper"

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  config.openapi_root = Rails.root.join("swagger").to_s

  # Define one or more Swagger documents and provide global metadata for each one
  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "IndieGameStore API",
        version: "v1",
        description: "API for the IndieGameStore - A platform for indie game developers to sell their games",
        contact: {
          name: "API Support",
          email: "support@indiegamestore.com"
        },
        license: {
          name: "MIT",
          url: "https://opensource.org/licenses/MIT"
        }
      },
      paths: {},
      servers: [
        {
          url: "http://localhost:3000",
          description: "Development server"
        },
        {
          url: "https://api.indiegamestore.com",
          description: "Production server"
        }
      ],
      components: {
        securitySchemes: {
          bearerAuth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: "JWT",
            description: "JWT token obtained from POST /api/v1/auth/login"
          }
        },
        schemas: {
          User: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              name: { type: :string, example: "John Doe" },
              email: { type: :string, format: :email, example: "john@example.com" },
              role: { type: :string, enum: %w[gamer developer admin], example: "gamer" },
              created_at: { type: :string, format: "date-time" },
              updated_at: { type: :string, format: "date-time" }
            },
            required: %w[id name email role]
          },
          Genre: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              name: { type: :string, example: "RPG" },
              description: { type: :string, example: "Role-playing games" }
            },
            required: %w[id name]
          },
          Game: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              title: { type: :string, example: "Epic Adventure" },
              description: { type: :string, example: "An amazing indie game" },
              price: {
                type: :object,
                properties: {
                  amount: { type: :string, example: "19.99" },
                  currency: { type: :string, example: "USD" },
                  formatted: { type: :string, example: "$19.99" }
                }
              },
              published: { type: :boolean, example: true },
              genre: { "$ref" => "#/components/schemas/Genre" },
              developer: {
                type: :object,
                properties: {
                  id: { type: :integer },
                  name: { type: :string }
                }
              },
              download_url: { type: :string, nullable: true, description: "Only visible to owners" },
              created_at: { type: :string, format: "date-time" },
              updated_at: { type: :string, format: "date-time" }
            },
            required: %w[id title description price published]
          },
          LibraryEntry: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              purchased_at: { type: :string, format: "date-time" },
              price_paid: {
                type: :object,
                properties: {
                  amount: { type: :string, example: "19.99" },
                  currency: { type: :string, example: "USD" },
                  formatted: { type: :string, example: "$19.99" }
                }
              },
              game: { "$ref" => "#/components/schemas/Game" }
            },
            required: %w[id purchased_at price_paid game]
          },
          Review: {
            type: :object,
            properties: {
              id: { type: :integer, example: 1 },
              rating: { type: :integer, minimum: 1, maximum: 5, example: 5 },
              content: { type: :string, example: "Great game! Highly recommended." },
              reviewer: {
                type: :object,
                properties: {
                  id: { type: :integer },
                  name: { type: :string, description: "Shows 'Deleted User' for soft-deleted users" }
                }
              },
              created_at: { type: :string, format: "date-time" },
              updated_at: { type: :string, format: "date-time" }
            },
            required: %w[id rating content reviewer]
          },
          Error: {
            type: :object,
            properties: {
              status: { type: :integer, example: 422 },
              error: { type: :string, example: "Unprocessable Entity" },
              message: { type: :string, example: "Validation failed" },
              details: {
                type: :array,
                items: { type: :string },
                example: [ "Title can't be blank" ]
              }
            },
            required: %w[status error message]
          },
          PaginationMeta: {
            type: :object,
            properties: {
              current_page: { type: :integer, example: 1 },
              per_page: { type: :integer, example: 20 },
              total_count: { type: :integer, example: 50 },
              total_pages: { type: :integer, example: 3 }
            }
          }
        }
      },
      tags: [
        { name: "Authentication", description: "Login and token management" },
        { name: "Users", description: "User registration and management" },
        { name: "Genres", description: "Game genre management" },
        { name: "Games", description: "Game catalog and management" },
        { name: "Library", description: "User's game library and purchases" },
        { name: "Reviews", description: "Game reviews and ratings" }
      ]
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'
  config.openapi_format = :yaml
end
