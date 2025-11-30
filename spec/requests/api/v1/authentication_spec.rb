# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Authentication API", type: :request do
  path "/api/v1/auth/login" do
    post "Authenticate user and get JWT token" do
      tags "Authentication"
      consumes "application/json"
      produces "application/json"

      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          auth: {
            type: :object,
            properties: {
              email: { type: :string, format: :email, example: "user@example.com" },
              password: { type: :string, example: "password123" }
            },
            required: %w[email password]
          }
        },
        required: %w[auth]
      }

      response "200", "Login successful" do
        schema type: :object,
               properties: {
                 token: { type: :string, description: "JWT token for authentication" },
                 user: {
                   type: :object,
                   properties: {
                     id: { type: :integer },
                     name: { type: :string },
                     email: { type: :string },
                     role: { type: :string }
                   }
                 }
               },
               required: %w[token user]

        let(:user) { User.create!(name: "Test User", email: "test@example.com", password: "password123", role: :gamer) }
        let(:credentials) { { auth: { email: user.email, password: "password123" } } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["token"]).to be_present
          expect(data["user"]["email"]).to eq(user.email)
        end
      end

      response "401", "Invalid credentials" do
        schema "$ref" => "#/components/schemas/Error"

        let(:credentials) { { auth: { email: "wrong@example.com", password: "wrongpassword" } } }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data["status"]).to eq(401)
        end
      end
    end
  end
end
