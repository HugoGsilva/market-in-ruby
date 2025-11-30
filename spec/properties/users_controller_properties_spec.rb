# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::UsersController, type: :controller do
  describe "POST #create" do
    it "creates user with valid data and returns JWT" do
      property_of {
        name = Rantly { sized(range(3, 20)) { string(:alpha) } }
        email = "newuser_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        role = Rantly { choose("gamer", "developer") }
        [ name, email, password, role ]
      }.check(25) do |name, email, password, role|
        post :create, params: { user: { name: name, email: email, password: password, role: role } }, format: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)

        # Token should be present
        expect(json["token"]).to be_present
        expect(json["token"].split(".").length).to eq(3)

        # User info should be present
        expect(json["user"]).to be_present
        expect(json["user"]["name"]).to eq(name)
        expect(json["user"]["email"]).to eq(email)
        expect(json["user"]["role"]).to eq(role)

        # User should be saved in database
        user = User.find(json["user"]["id"])
        expect(user).to be_present
        expect(user.name).to eq(name)

        # Cleanup
        user.delete
      end
    end

    it "returns 422 for password less than 8 characters" do
      property_of {
        name = Rantly { sized(range(3, 20)) { string(:alpha) } }
        email = "shortpwd_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(1, 7)) { string(:alnum) } }
        [ name, email, password ]
      }.check(25) do |name, email, password|
        post :create, params: { user: { name: name, email: email, password: password, role: "gamer" } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unprocessable Entity")
        expect(json["details"]).to include(a_string_matching(/password/i))
      end
    end

    it "returns 422 for duplicate email" do
      property_of {
        email = "dup_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        # Create first user
        existing = User.create!(name: "Existing", email: email, password: password, role: :gamer)

        # Try to create duplicate
        post :create, params: { user: { name: "New User", email: email, password: password, role: "gamer" } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["details"]).to include(a_string_matching(/email/i))

        # Cleanup
        existing.delete
      end
    end

    it "returns 422 for invalid email format" do
      property_of {
        name = Rantly { sized(range(3, 20)) { string(:alpha) } }
        email = Rantly { sized(range(5, 15)) { string(:alpha) } } # No @ symbol
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ name, email, password ]
      }.check(25) do |name, email, password|
        post :create, params: { user: { name: name, email: email, password: password, role: "gamer" } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["details"]).to include(a_string_matching(/email/i))
      end
    end
  end

  describe "DELETE #destroy" do
    it "allows user to delete themselves" do
      property_of {
        email = "selfdelete_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        user = User.create!(name: "Test User", email: email, password: password, role: :gamer)

        # Set current user in request environment
        request.env["current_user"] = user

        delete :destroy, params: { id: user.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["message"]).to eq("User deleted successfully")

        # User should be soft-deleted
        user.reload
        expect(user).to be_discarded

        # Cleanup
        user.delete
      end
    end

    it "allows admin to delete any user" do
      property_of {
        admin_email = "admin_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        user_email = "user_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ admin_email, user_email, password ]
      }.check(25) do |admin_email, user_email, password|
        admin = User.create!(name: "Admin", email: admin_email, password: password, role: :admin)
        user = User.create!(name: "User", email: user_email, password: password, role: :gamer)

        # Set admin as current user
        request.env["current_user"] = admin

        delete :destroy, params: { id: user.id }, format: :json

        expect(response).to have_http_status(:ok)

        # User should be soft-deleted
        user.reload
        expect(user).to be_discarded

        # Cleanup
        admin.delete
        user.delete
      end
    end

    it "returns 403 when non-admin tries to delete another user" do
      property_of {
        email1 = "user1_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        email2 = "user2_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email1, email2, password ]
      }.check(25) do |email1, email2, password|
        user1 = User.create!(name: "User 1", email: email1, password: password, role: :gamer)
        user2 = User.create!(name: "User 2", email: email2, password: password, role: :gamer)

        # Set user1 as current user trying to delete user2
        request.env["current_user"] = user1

        delete :destroy, params: { id: user2.id }, format: :json

        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Forbidden")

        # User2 should NOT be deleted
        expect(user2.reload).not_to be_discarded

        # Cleanup
        user1.delete
        user2.delete
      end
    end

    it "returns 401 when not authenticated" do
      property_of {
        email = "noauth_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        password = Rantly { sized(range(8, 20)) { string(:alnum) } }
        [ email, password ]
      }.check(25) do |email, password|
        user = User.create!(name: "Test User", email: email, password: password, role: :gamer)

        # No current user set
        request.env["current_user"] = nil

        delete :destroy, params: { id: user.id }, format: :json

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unauthorized")

        # User should NOT be deleted
        expect(user.reload).not_to be_discarded

        # Cleanup
        user.delete
      end
    end
  end
end
