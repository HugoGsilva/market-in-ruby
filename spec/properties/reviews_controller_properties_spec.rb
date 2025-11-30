# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe Api::V1::Games::ReviewsController, type: :controller do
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
    it "returns reviews for a game with pagination" do
      property_of {
        count = Rantly { range(1, 4) }
        count
      }.check(15) do |count|
        game, developer, genre = create_game_with_deps(title: "ReviewGame_#{SecureRandom.hex(4)}")
        reviews = []
        gamers = []

        count.times do |i|
          gamer = User.create!(
            name: "Gamer #{i}",
            email: "gamer_#{SecureRandom.hex(4)}@example.com",
            password: "password123",
            role: :gamer
          )
          LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
          review = Review.create!(user: gamer, game: game, rating: rand(1..5), content: "Review #{i}")
          gamers << gamer
          reviews << review
        end

        get :index, params: { game_id: game.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["reviews"].length).to eq(count)
        expect(json["meta"]["total_count"]).to eq(count)

        # Cleanup
        reviews.each(&:delete)
        LibraryEntry.where(user_id: gamers.map(&:id)).delete_all
        gamers.each(&:delete)
        game.delete
        developer.delete
        genre.delete
      end
    end

    it "shows anonymized name for soft-deleted reviewer" do
      game, developer, genre = create_game_with_deps(title: "AnonGame_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Original Name",
        email: "anon_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
      review = Review.create!(user: gamer, game: game, rating: 5, content: "Great game!")

      # Soft delete the user
      gamer.discard

      get :index, params: { game_id: game.id }, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["reviews"].first["reviewer"]["name"]).to eq("Deleted User")

      # Cleanup
      review.delete
      LibraryEntry.where(user: gamer).delete_all
      gamer.delete
      game.delete
      developer.delete
      genre.delete
    end
  end

  describe "POST #create" do
    it "allows owner to create review" do
      property_of {
        rating = Rantly { range(1, 5) }
        content = "Review content #{Rantly { sized(20) { string(:alpha) } }}"
        [ rating, content ]
      }.check(15) do |rating, content|
        game, developer, genre = create_game_with_deps(title: "CreateReview_#{SecureRandom.hex(4)}")

        gamer = User.create!(
          name: "Gamer",
          email: "gamer_cr_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)

        request.env["current_user"] = gamer

        post :create, params: { game_id: game.id, review: { rating: rating, content: content } }, format: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["rating"]).to eq(rating)
        expect(json["content"]).to eq(content)
        expect(json["reviewer"]["id"]).to eq(gamer.id)

        # Cleanup
        Review.where(user: gamer).delete_all
        LibraryEntry.where(user: gamer).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    it "returns 403 for non-owner" do
      game, developer, genre = create_game_with_deps(title: "NoOwn_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_no_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      # No library entry - doesn't own the game

      request.env["current_user"] = gamer

      post :create, params: { game_id: game.id, review: { rating: 5, content: "Great!" } }, format: :json

      expect(response).to have_http_status(:forbidden)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Forbidden")

      # Cleanup
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "returns 409 for duplicate review" do
      game, developer, genre = create_game_with_deps(title: "DupReview_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_dup_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
      Review.create!(user: gamer, game: game, rating: 4, content: "First review")

      request.env["current_user"] = gamer

      post :create, params: { game_id: game.id, review: { rating: 5, content: "Second review" } }, format: :json

      expect(response).to have_http_status(:conflict)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Conflict")

      # Cleanup
      Review.where(user: gamer).delete_all
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "returns 422 for invalid rating" do
      property_of {
        invalid_rating = Rantly { choose(0, 6, 7, -1, 100) }
        invalid_rating
      }.check(15) do |invalid_rating|
        game, developer, genre = create_game_with_deps(title: "BadRating_#{SecureRandom.hex(4)}")

        gamer = User.create!(
          name: "Gamer",
          email: "gamer_bad_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)

        request.env["current_user"] = gamer

        post :create, params: { game_id: game.id, review: { rating: invalid_rating, content: "Test" } }, format: :json

        expect(response).to have_http_status(:unprocessable_entity)

        # Cleanup
        LibraryEntry.where(user: gamer).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    it "returns 401 when not authenticated" do
      game, developer, genre = create_game_with_deps(title: "NoAuth_#{SecureRandom.hex(4)}")
      request.env["current_user"] = nil

      post :create, params: { game_id: game.id, review: { rating: 5, content: "Test" } }, format: :json

      expect(response).to have_http_status(:unauthorized)

      # Cleanup
      game.delete
      developer.delete
      genre.delete
    end
  end
end

RSpec.describe Api::V1::ReviewsController, type: :controller do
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

  describe "PATCH #update" do
    it "allows owner to update their review" do
      property_of {
        new_rating = Rantly { range(1, 5) }
        new_content = "Updated content #{Rantly { sized(20) { string(:alpha) } }}"
        [ new_rating, new_content ]
      }.check(15) do |new_rating, new_content|
        game, developer, genre = create_game_with_deps(title: "UpdateReview_#{SecureRandom.hex(4)}")

        gamer = User.create!(
          name: "Gamer",
          email: "gamer_upd_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
        review = Review.create!(user: gamer, game: game, rating: 3, content: "Original")

        request.env["current_user"] = gamer

        patch :update, params: { id: review.id, review: { rating: new_rating, content: new_content } }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["rating"]).to eq(new_rating)
        expect(json["content"]).to eq(new_content)

        # Verify in database
        review.reload
        expect(review.rating).to eq(new_rating)
        expect(review.content).to eq(new_content)

        # Cleanup
        review.delete
        LibraryEntry.where(user: gamer).delete_all
        game.delete
        developer.delete
        genre.delete
        gamer.delete
      end
    end

    it "returns 403 for non-owner" do
      game, developer, genre = create_game_with_deps(title: "OtherReview_#{SecureRandom.hex(4)}")

      owner = User.create!(
        name: "Owner",
        email: "owner_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: owner, game: game, price_paid: game.price)
      review = Review.create!(user: owner, game: game, rating: 4, content: "Owner's review")

      other_user = User.create!(
        name: "Other",
        email: "other_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )

      request.env["current_user"] = other_user

      patch :update, params: { id: review.id, review: { rating: 1, content: "Hacked!" } }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Verify not changed
      review.reload
      expect(review.rating).to eq(4)

      # Cleanup
      review.delete
      LibraryEntry.where(user: owner).delete_all
      game.delete
      developer.delete
      genre.delete
      owner.delete
      other_user.delete
    end
  end

  describe "DELETE #destroy" do
    it "allows owner to delete their review" do
      game, developer, genre = create_game_with_deps(title: "DelOwn_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_del_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
      review = Review.create!(user: gamer, game: game, rating: 4, content: "To delete")
      review_id = review.id

      request.env["current_user"] = gamer

      delete :destroy, params: { id: review.id }, format: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["message"]).to eq("Review deleted successfully")

      # Verify deleted
      expect(Review.find_by(id: review_id)).to be_nil

      # Cleanup
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end

    it "allows admin to delete any review" do
      game, developer, genre = create_game_with_deps(title: "DelAdmin_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_adm_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
      review = Review.create!(user: gamer, game: game, rating: 4, content: "User's review")
      review_id = review.id

      admin = User.create!(
        name: "Admin",
        email: "admin_del_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :admin
      )

      request.env["current_user"] = admin

      delete :destroy, params: { id: review.id }, format: :json

      expect(response).to have_http_status(:ok)

      # Verify deleted
      expect(Review.find_by(id: review_id)).to be_nil

      # Cleanup
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
      admin.delete
    end

    it "returns 403 for non-owner non-admin" do
      game, developer, genre = create_game_with_deps(title: "DelForbid_#{SecureRandom.hex(4)}")

      owner = User.create!(
        name: "Owner",
        email: "owner_fb_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: owner, game: game, price_paid: game.price)
      review = Review.create!(user: owner, game: game, rating: 4, content: "Owner's review")

      other_user = User.create!(
        name: "Other",
        email: "other_fb_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )

      request.env["current_user"] = other_user

      delete :destroy, params: { id: review.id }, format: :json

      expect(response).to have_http_status(:forbidden)

      # Verify not deleted
      expect(Review.find_by(id: review.id)).to be_present

      # Cleanup
      review.delete
      LibraryEntry.where(user: owner).delete_all
      game.delete
      developer.delete
      genre.delete
      owner.delete
      other_user.delete
    end

    it "returns 401 when not authenticated" do
      game, developer, genre = create_game_with_deps(title: "DelNoAuth_#{SecureRandom.hex(4)}")

      gamer = User.create!(
        name: "Gamer",
        email: "gamer_na_#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        role: :gamer
      )
      LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
      review = Review.create!(user: gamer, game: game, rating: 4, content: "Review")

      request.env["current_user"] = nil

      delete :destroy, params: { id: review.id }, format: :json

      expect(response).to have_http_status(:unauthorized)

      # Cleanup
      review.delete
      LibraryEntry.where(user: gamer).delete_all
      game.delete
      developer.delete
      genre.delete
      gamer.delete
    end
  end
end
