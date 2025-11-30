# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Users API", type: :request do
  path "/api/v1/users" do
    post "Register a new user" do
      tags "Users"
      consumes "application/json"
      produces "application/json"

      parameter name: :user_params, in: :body, schema: {
        type: :object,
        properties: {
          user: {
            type: :object,
            properties: {
              name: { type: :string, example: "John Doe" },
              email: { type: :string, format: :email, example: "john@example.com" },
              password: { type: :string, minLength: 8, example: "password123" },
              role: { type: :string, enum: %w[gamer developer], example: "gamer" }
            },
            required: %w[name email password]
          }
        },
        required: %w[user]
      }

      response "201", "User created successfully" do
        schema type: :object,
               properties: {
                 id: { type: :integer },
                 name: { type: :string },
                 email: { type: :string },
                 role: { type: :string }
               }

        let(:user_params) do
          {
            user: {
              name: "New User",
              email: "newuser_#{SecureRandom.hex(4)}@example.com",
              password: "password123",
              role: "gamer"
            }
          }
        end

        run_test!
      end

      response "422", "Validation errors" do
        schema "$ref" => "#/components/schemas/Error"

        let(:user_params) do
          {
            user: {
              name: "Bad User",
              email: "bad@example.com",
              password: "short" # Too short
            }
          }
        end

        run_test!
      end
    end
  end

  path "/api/v1/users/{id}" do
    delete "Soft delete a user" do
      tags "Users"
      produces "application/json"
      security [ bearerAuth: [] ]

      parameter name: :id, in: :path, type: :integer, description: "User ID"
      parameter name: :Authorization, in: :header, type: :string, required: true,
                description: "Bearer token"

      response "200", "User deleted successfully" do
        schema type: :object,
               properties: {
                 message: { type: :string, example: "User deleted successfully" }
               }

        let(:user) { User.create!(name: "To Delete", email: "delete@example.com", password: "password123", role: :gamer) }
        let(:id) { user.id }
        let(:token) { JwtService.encode(user.id, user.role) }
        let(:Authorization) { "Bearer #{token}" }

        run_test!
      end

      response "401", "Unauthorized" do
        schema "$ref" => "#/components/schemas/Error"

        let(:user) { User.create!(name: "Test", email: "test@example.com", password: "password123", role: :gamer) }
        let(:id) { user.id }
        let(:Authorization) { "Bearer invalid_token" }

        run_test!
      end

      response "403", "Forbidden - Can only delete own account" do
        schema "$ref" => "#/components/schemas/Error"

        let(:user1) { User.create!(name: "User 1", email: "user1@example.com", password: "password123", role: :gamer) }
        let(:user2) { User.create!(name: "User 2", email: "user2@example.com", password: "password123", role: :gamer) }
        let(:id) { user1.id }
        let(:token) { JwtService.encode(user2.id, user2.role) }
        let(:Authorization) { "Bearer #{token}" }

        run_test!
      end
    end
  end
end
