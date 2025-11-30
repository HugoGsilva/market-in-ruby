# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::GamesController, type: :controller do
  # Helper to create a game with all dependencies
  def create_game_with_deps(title:, published: true)
    developer = User.create!(
      name: "Developer",
      email: "dev_#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      role: :developer
    )
    genre = Genre.create!(name: "Genre_#{SecureRandom.hex(4)}", description: "Test")
    game = Game.create!(
      title: title,
      description: "Description for #{title}",
      price: Money.new(1999, "USD"),
      download_url: "https://example.com/#{title.parameterize}",
      developer: developer,
      genre: genre,
      published: published
    )
    [ game, developer, genre ]
  end

  describe "GET #index" do
    it "returns only published games with pagination" do
      property_of {
        count = Rantly { range(2, 5) }
        count
      }.check(15) do |count|
        games = []
        developers = []
        genres = []

        # Create published games
        count.times do |i|
          game, dev, genre = create_game_with_deps(title: "Published_#{SecureRandom.hex(4)}_#{i}", published: true)
          games << game
          developers << dev
          genres << genre
        end

        # Create one unpublished game
        unpub_game, unpub_dev, unpub_genre = create_game_with_deps(title: "Unpublished_#{SecureRandom.hex(4)}", published: false)

        get :index, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        # Should have games array and meta
        expect(json["games"]).to be_an(Array)
        expect(json["meta"]).to be_present

        # All returned games should be from our published set
        returned_ids = json["games"].map { |g| g["id"] }
        games.each do |game|
          expect(returned_ids).to include(game.id)
        end

        # Unpublished game should NOT be in results
        expect(returned_ids).not_to include(unpub_game.id)

        # Cleanup
        (games + [ unpub_game ]).each(&:delete)
        (developers + [ unpub_dev ]).each(&:delete)
        (genres + [ unpub_genre ]).each(&:delete)
      end
    end

    it "includes genre and developer associations" do
      game, developer, genre = create_game_with_deps(title: "Assoc_Test_#{SecureRandom.hex(4)}")

      get :index, format: :json

      json = JSON.parse(response.body)
      game_json = json["games"].find { |g| g["id"] == game.id }

      expect(game_json).to be_present
      expect(game_json["genre"]).to be_present
      expect(game_json["genre"]["id"]).to eq(genre.id)
      expect(game_json["developer"]).to be_present
      expect(game_json["developer"]["id"]).to eq(developer.id)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end

    it "excludes download_url in listings for non-owners" do
      game, developer, genre = create_game_with_deps(title: "NoUrl_#{SecureRandom.hex(4)}")

      get :index, format: :json

      json = JSON.parse(response.body)
      game_json = json["games"].find { |g| g["id"] == game.id }

      expect(game_json["download_url"]).to be_nil

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end
  end

  describe "GET #show" do
    it "returns game details for published game" do
      property_of {
        title = "Show_#{Rantly { sized(8) { string(:alpha) } }}"
        title
      }.check(15) do |title|
        game, developer, genre = create_game_with_deps(title: title)

        get :show, params: { id: game.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["id"]).to eq(game.id)
        expect(json["title"]).to eq(title)
        expect(json["genre"]["id"]).to eq(genre.id)

        # Cleanup
        game.delete
        developer.delete
        genre.delete
      end
    end

    it "includes download_url for game owner" do
      property_of {
        title = "Owner_#{Rantly { sized(8) { string(:alpha) } }}"
        title
      }.check(15) do |title|
        game, developer, genre = create_game_with_deps(title: title)

        # Create a gamer who owns the game
        gamer = User.create!(
          name: "Gamer",
          email: "gamer_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)

        request.env["current_user"] = gamer

        get :show, params: { id: game.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["download_url"]).to eq(game.download_url)

        # Cleanup
        LibraryEntry.where(user: gamer, game: game).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    it "excludes download_url for non-owner" do
      game, developer, genre = create_game_with_deps(title: "NonOwner_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_no_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      get :show, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["download_url"]).to be_nil

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "returns 403 for unpublished game when not owner/developer/admin" do
      game, developer, genre = create_game_with_deps(title: "Unpub_#{SecureRandom.hex(4)}", published: false)

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_unp_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      get :show, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "allows developer to view their own unpublished game" do
      game, developer, genre = create_game_with_deps(title: "DevUnpub_#{SecureRandom.hex(4)}", published: false)

      request.env["current_user"] = developer

      get :show, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(game.id)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end

    it "allows admin to view unpublished game" do
      game, developer, genre = create_game_with_deps(title: "AdminUnpub_#{SecureRandom.hex(4)}", published: false)

      admin = User.create!(
        name: "Admin",
        email: "admin_unp_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :admin
      )
      request.env["current_user"] = admin

      get :show, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:ok)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      admin.delete
    end
  end

  describe "POST #create" do
    it "allows developer to create game" do
      property_of {
        title = "New_#{Rantly { sized(8) { string(:alpha) } }}"
        price = Rantly { range(100, 9999) }
        [ title, price ]
      }.check(15) do |title, price|
        developer = User.create!(
          name: "Developer",
          email: "dev_cr_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :developer
        )
        genre = Genre.create!(name: "Genre_cr_#{SecureRandom.hex(4)}", description: "Test")

        request.env["current_user"] = developer

        post :create, params: {
          game: {
            title: title,
            description: "A great game",
            price_cents: price,
            currency: "USD",
            download_url: "https://example.com/#{title.parameterize}",
            genre_id: genre.id
          }
        }, format: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["title"]).to eq(title)
        expect(json["developer"]["id"]).to eq(developer.id)
        expect(json["published"]).to be true

        # Cleanup
        Game.find(json["id"]).delete
        developer.delete
        genre.delete
      end
    end

    it "returns 403 for gamer trying to create game" do
      gamer = User.create!(
        name: "Gamer",
        email: "gamer_cr_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      genre = Genre.create!(name: "Genre_gm_#{SecureRandom.hex(4)}", description: "Test")

      request.env["current_user"] = gamer

      post :create, params: {
        game: {
          title: "Blocked Game",
          description: "Should not work",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/blocked",
          genre_id: genre.id
        }
      }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Cleanup
      gamer.delete
      genre.delete
    end

    it "returns 401 when not authenticated" do
      genre = Genre.create!(name: "Genre_noauth_#{SecureRandom.hex(4)}", description: "Test")
      request.env["current_user"] = nil

      post :create, params: {
        game: {
          title: "No Auth Game",
          description: "Should fail",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/noauth",
          genre_id: genre.id
        }
      }, format: :json

      expect(response).to have_http_status(:unauthorized)

      # Cleanup
      genre.delete
    end
  end

  describe "PATCH #update" do
    it "allows developer to update their own game" do
      property_of {
        new_title = "Updated_#{Rantly { sized(8) { string(:alpha) } }}"
        new_title
      }.check(15) do |new_title|
        game, developer, genre = create_game_with_deps(title: "Original_#{SecureRandom.hex(4)}")

        request.env["current_user"] = developer

        patch :update, params: { id: game.id, game: { title: new_title } }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["title"]).to eq(new_title)

        # Verify in database
        game.reload
        expect(game.title).to eq(new_title)

        # Cleanup
        game.delete
        developer.delete
        genre.delete
      end
    end

    it "returns 403 for developer updating another's game" do
      game, developer, genre = create_game_with_deps(title: "Other_#{SecureRandom.hex(4)}")

      other_dev = User.create!(
        name: "Other Dev",
        email: "other_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :developer
      )
      request.env["current_user"] = other_dev

      patch :update, params: { id: game.id, game: { title: "Hacked" } }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      other_dev.delete
    end

    it "allows admin to update any game" do
      game, developer, genre = create_game_with_deps(title: "AdminUpdate_#{SecureRandom.hex(4)}")

      admin = User.create!(
        name: "Admin",
        email: "admin_upd_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :admin
      )
      request.env["current_user"] = admin

      patch :update, params: { id: game.id, game: { title: "Admin Changed" } }, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq("Admin Changed")

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      admin.delete
    end
  end

  describe "DELETE #destroy" do
    it "allows admin to unpublish game" do
      property_of {
        title = "ToUnpub_#{Rantly { sized(8) { string(:alpha) } }}"
        title
      }.check(15) do |title|
        game, developer, genre = create_game_with_deps(title: title)

        admin = User.create!(
          name: "Admin",
          email: "admin_del_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :admin
        )
        request.env["current_user"] = admin

        delete :destroy, params: { id: game.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["message"]).to eq("Game unpublished successfully")

        # Verify game is unpublished, not deleted
        game.reload
        expect(game.published).to be false

        # Cleanup
        game.delete
        developer.delete
        genre.delete
        admin.delete
      end
    end

    it "returns 403 for developer trying to unpublish" do
      game, developer, genre = create_game_with_deps(title: "NoUnpub_#{SecureRandom.hex(4)}")

      request.env["current_user"] = developer

      delete :destroy, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Verify game is still published
      game.reload
      expect(game.published).to be true

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end

    it "returns 403 for gamer trying to unpublish" do
      game, developer, genre = create_game_with_deps(title: "GamerUnpub_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_del_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      request.env["current_user"] = gamer

      delete :destroy, params: { id: game.id }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end
  end
end
