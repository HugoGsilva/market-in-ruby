# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::GenresController, type: :controller do
  describe "GET #index" do
    it "returns all genres without authentication" do
      property_of {
        count = Rantly { range(1, 5) }
        names = count.times.map { |i| "Genre_#{Rantly { sized(8) { string(:alpha) } }}_#{i}" }
        names
      }.check(25) do |names|
        # Create genres
        genres = names.map { |name| Genre.create!(name: name, description: "Description for #{name}") }

        get :index, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        # Should return all created genres
        expect(json.length).to be >= names.length
        names.each do |name|
          expect(json.any? { |g| g["name"] == name }).to be true
        end

        # Cleanup
        genres.each(&:delete)
      end
    end
  end

  describe "GET #show" do
    it "returns genre by id without authentication" do
      property_of {
        name = "Show_#{Rantly { sized(8) { string(:alpha) } }}"
        description = Rantly { sized(range(10, 50)) { string(:alpha) } }
        [ name, description ]
      }.check(25) do |name, description|
        genre = Genre.create!(name: name, description: description)

        get :show, params: { id: genre.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["id"]).to eq(genre.id)
        expect(json["name"]).to eq(name)
        expect(json["description"]).to eq(description)

        # Cleanup
        genre.delete
      end
    end

    it "returns 404 for non-existent genre" do
      get :show, params: { id: 999999 }, format: :json

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Not Found")
    end
  end

  describe "POST #create" do
    it "allows admin to create genre" do
      property_of {
        name = "Create_#{Rantly { sized(8) { string(:alpha) } }}"
        description = Rantly { sized(range(10, 50)) { string(:alpha) } }
        [ name, description ]
      }.check(25) do |name, description|
        admin = User.create!(
          name: "Admin",
          email: "admin_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        post :create, params: { genre: { name: name, description: description } }, format: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["name"]).to eq(name)
        expect(json["description"]).to eq(description)

        # Verify in database
        genre = Genre.find(json["id"])
        expect(genre.name).to eq(name)

        # Cleanup
        genre.delete
        admin.delete
      end
    end

    it "returns 403 for non-admin users" do
      property_of {
        email = "user_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        role = Rantly { choose(:gamer, :developer) }
        [ email, role ]
      }.check(25) do |email, role|
        user = User.create!(
          name: "User",
          email: email,
          password: "password123",
          role: role
        )
        request.env["current_user"] = user

        post :create, params: { genre: { name: "Test Genre", description: "Test" } }, format: :json

        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Forbidden")

        # Cleanup
        user.delete
      end
    end

    it "returns 401 when not authenticated" do
      request.env["current_user"] = nil

      post :create, params: { genre: { name: "Test", description: "Test" } }, format: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 422 for duplicate genre name" do
      property_of {
        name = "Dup_#{Rantly { sized(8) { string(:alpha) } }}"
        name
      }.check(25) do |name|
        existing = Genre.create!(name: name, description: "Existing")
        admin = User.create!(
          name: "Admin",
          email: "admin_dup_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        post :create, params: { genre: { name: name, description: "New" } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["details"]).to include(a_string_matching(/name/i))

        # Cleanup
        existing.delete
        admin.delete
      end
    end
  end

  describe "PATCH #update" do
    it "allows admin to update genre" do
      property_of {
        old_name = "Old_#{Rantly { sized(8) { string(:alpha) } }}"
        new_name = "New_#{Rantly { sized(8) { string(:alpha) } }}"
        new_description = Rantly { sized(range(10, 50)) { string(:alpha) } }
        [ old_name, new_name, new_description ]
      }.check(25) do |old_name, new_name, new_description|
        genre = Genre.create!(name: old_name, description: "Old description")
        admin = User.create!(
          name: "Admin",
          email: "admin_upd_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        patch :update, params: { id: genre.id, genre: { name: new_name, description: new_description } }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["name"]).to eq(new_name)
        expect(json["description"]).to eq(new_description)

        # Verify in database
        genre.reload
        expect(genre.name).to eq(new_name)

        # Cleanup
        genre.delete
        admin.delete
      end
    end

    it "returns 403 for non-admin users" do
      property_of {
        email = "user_upd_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        role = Rantly { choose(:gamer, :developer) }
        [ email, role ]
      }.check(25) do |email, role|
        genre = Genre.create!(name: "Genre_#{email}", description: "Test")
        user = User.create!(
          name: "User",
          email: email,
          password: "password123",
          role: role
        )
        request.env["current_user"] = user

        patch :update, params: { id: genre.id, genre: { name: "Updated" } }, format: :json

        expect(response).to have_http_status(:forbidden)

        # Cleanup
        genre.delete
        user.delete
      end
    end
  end

  describe "DELETE #destroy" do
    it "allows admin to delete genre without games" do
      property_of {
        name = "Delete_#{Rantly { sized(8) { string(:alpha) } }}"
        name
      }.check(25) do |name|
        genre = Genre.create!(name: name, description: "To be deleted")
        admin = User.create!(
          name: "Admin",
          email: "admin_del_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        delete :destroy, params: { id: genre.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["message"]).to eq("Genre deleted successfully")

        # Verify deleted
        expect(Genre.find_by(id: genre.id)).to be_nil

        # Cleanup
        admin.delete
      end
    end

    it "returns 422 when genre has associated games" do
      property_of {
        name = "WithGames_#{Rantly { sized(8) { string(:alpha) } }}"
        name
      }.check(25) do |name|
        genre = Genre.create!(name: name, description: "Has games")
        developer = User.create!(
          name: "Developer",
          email: "dev_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :developer
        )
        game = Game.create!(
          title: "Game for #{name}",
          description: "Test game",
          price: Money.new(1000, "USD"),
          download_url: "https://example.com/game",
          developer: developer,
          genre: genre
        )
        admin = User.create!(
          name: "Admin",
          email: "admin_gm_#{Rantly { sized(8) { string(:alpha) } }}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        delete :destroy, params: { id: genre.id }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Unprocessable Entity")

        # Verify NOT deleted
        expect(Genre.find_by(id: genre.id)).to be_present

        # Cleanup
        game.delete
        genre.delete
        developer.delete
        admin.delete
      end
    end

    it "returns 403 for non-admin users" do
      property_of {
        email = "user_del_#{Rantly { sized(8) { string(:alpha) } }}@example.com"
        role = Rantly { choose(:gamer, :developer) }
        [ email, role ]
      }.check(25) do |email, role|
        genre = Genre.create!(name: "Genre_del_#{email}", description: "Test")
        user = User.create!(
          name: "User",
          email: email,
          password: "password123",
          role: role
        )
        request.env["current_user"] = user

        delete :destroy, params: { id: genre.id }, format: :json

        expect(response).to have_http_status(:forbidden)

        # Verify NOT deleted
        expect(Genre.find_by(id: genre.id)).to be_present

        # Cleanup
        genre.delete
        user.delete
      end
    end
  end
end
