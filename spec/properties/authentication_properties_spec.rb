# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::AuthenticationController, type: :controller do
  describe "POST #login" do
    it "returns JWT token and user info for valid credentials" do
      property_of {
        email = "user_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        role = Rantly { choose(:gamer, :developer, :admin) }
        [ email, password, role ]
      }.check(25) do |email, password, role|
        user = User.create!(
          name: "Test User",
          email: email,
          password: password,
          role: role
        )

        post :login, params: { auth: { email: email, password: password } }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        # Token should be present
        expect(json["token"]).to be_present
        expect(json["token"]).to be_a(String)

        # Token should be a valid JWT (3 parts separated by dots)
        expect(json["token"].split(".").length).to eq(3)

        # User info should be present and correct
        expect(json["user"]).to be_present
        expect(json["user"]["id"]).to eq(user.id)
        expect(json["user"]["email"]).to eq(email)
        expect(json["user"]["role"]).to eq(role.to_s)

        # Token should be decodable and contain correct user info
        decoded = JwtService.decode(json["token"])
        expect(decoded[:user_id]).to eq(user.id)
        expect(decoded[:role]).to eq(role.to_s)

        # Cleanup
        user.delete
      end
    end

    it "returns unauthorized for invalid password" do
      property_of {
        email = "user_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        wrong_password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        guard wrong_password != password
        [ email, password, wrong_password ]
      }.check(25) do |email, password, wrong_password|
        user = User.create!(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        # Wrong password should fail
        post :login, params: { auth: { email: email, password: wrong_password } }, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unauthorized")
        expect(json["message"]).to eq("Invalid email or password")
        expect(json["token"]).to be_nil

        # Cleanup
        user.delete
      end
    end

    it "returns unauthorized for non-existent user" do
      property_of {
        email = "nonexistent_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        # Ensure no user with this email exists
        User.where(email: email).delete_all

        post :login, params: { auth: { email: email, password: password } }, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unauthorized")
        expect(json["message"]).to eq("Invalid email or password")
        expect(json["token"]).to be_nil
      end
    end

    it "returns unauthorized for soft-deleted user" do
      property_of {
        email = "deleted_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        user = User.create!(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )
        user.discard

        # Soft-deleted user should not be able to login
        post :login, params: { auth: { email: email, password: password } }, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unauthorized")
        expect(json["token"]).to be_nil

        # Cleanup
        user.delete
      end
    end

    it "returns JWT token with valid expiration time" do
      property_of {
        email = "jwt_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        user = User.create!(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        post :login, params: { auth: { email: email, password: password } }, format: :json

        json = JSON.parse(response.body)
        token = json["token"]

        # Token should have expiration in the future
        decoded = JwtService.decode(token)
        expect(decoded[:exp]).to be > Time.current.to_i

        # Token should expire within 24 hours
        expect(decoded[:exp]).to be <= 24.hours.from_now.to_i

        # Cleanup
        user.delete
      end
    end
  end
end
