# frozen_string_literal: true

require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe "Pagination", type: :controller do
  # Clean up database before each test to ensure accurate counts
  before(:each) do
    Review.delete_all
    LibraryEntry.delete_all
    Game.delete_all
    Genre.delete_all
    User.delete_all
  end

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

  describe Api::V1::GamesController, type: :controller do
    describe "pagination configuration" do
      it "returns default 20 games per page when per_page not specified" do
        # Create 25 published games
        games_data = []
        25.times do |i|
          game, dev, genre = create_game_with_deps(title: "PagGame #{i}_#{SecureRandom.hex(4)}")
          games_data << { game: game, dev: dev, genre: genre }
        end

        get :index, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["games"].length).to eq(20)
        expect(json["meta"]["per_page"]).to eq(20)
        expect(json["meta"]["total_count"]).to eq(25)
        expect(json["meta"]["total_pages"]).to eq(2)
        expect(json["meta"]["current_page"]).to eq(1)

        # Cleanup
        games_data.each do |data|
          data[:game].delete
          data[:dev].delete
          data[:genre].delete
        end
      end

      it "respects max 100 per_page for games" do
        # Create 5 games
        games_data = []
        5.times do |i|
          game, dev, genre = create_game_with_deps(title: "MaxGame #{i}_#{SecureRandom.hex(4)}")
          games_data << { game: game, dev: dev, genre: genre }
        end

        # Request 200 per page (should be capped at 100)
        get :index, params: { per_page: 200 }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["meta"]["per_page"]).to eq(100)

        # Cleanup
        games_data.each do |data|
          data[:game].delete
          data[:dev].delete
          data[:genre].delete
        end
      end

      it "handles page navigation correctly" do
        property_of {
          page = Rantly { range(1, 5) }
          page
        }.check(10) do |page|
          # Create 50 games
          games_data = []
          50.times do |i|
            game, dev, genre = create_game_with_deps(title: "NavGame #{i}_#{SecureRandom.hex(4)}")
            games_data << { game: game, dev: dev, genre: genre }
          end

          get :index, params: { page: page, per_page: 10 }, format: :json

          expect(response).to have_http_status(:ok)
          json = JSON.parse(response.body)

          expect(json["meta"]["current_page"]).to eq(page)
          expect(json["meta"]["per_page"]).to eq(10)
          expect(json["meta"]["total_count"]).to eq(50)
          expect(json["meta"]["total_pages"]).to eq(5)

          if page <= 5
            expected_count = page < 5 ? 10 : 10
            expect(json["games"].length).to eq(expected_count)
          end

          # Cleanup
          games_data.each do |data|
            data[:game].delete
            data[:dev].delete
            data[:genre].delete
          end
        end
      end

      it "includes all required pagination metadata fields" do
        property_of {
          count = Rantly { range(1, 25) }
          page = Rantly { range(1, 3) }
          per_page = Rantly { range(5, 20) }
          [ count, page, per_page ]
        }.check(15) do |count, page, per_page|
          games_data = []
          count.times do |i|
            game, dev, genre = create_game_with_deps(title: "MetaGame #{i}_#{SecureRandom.hex(4)}")
            games_data << { game: game, dev: dev, genre: genre }
          end

          get :index, params: { page: page, per_page: per_page }, format: :json

          expect(response).to have_http_status(:ok)
          json = JSON.parse(response.body)

          # Verify all required meta fields are present
          expect(json["meta"]).to have_key("current_page")
          expect(json["meta"]).to have_key("per_page")
          expect(json["meta"]).to have_key("total_count")
          expect(json["meta"]).to have_key("total_pages")

          # Verify meta values are correct types
          expect(json["meta"]["current_page"]).to be_a(Integer)
          expect(json["meta"]["per_page"]).to be_a(Integer)
          expect(json["meta"]["total_count"]).to be_a(Integer)
          expect(json["meta"]["total_pages"]).to be_a(Integer)

          # Verify total_pages calculation
          expected_pages = (count.to_f / json["meta"]["per_page"]).ceil
          expect(json["meta"]["total_pages"]).to eq(expected_pages)

          # Cleanup
          games_data.each do |data|
            data[:game].delete
            data[:dev].delete
            data[:genre].delete
          end
        end
      end
    end
  end

  describe Api::V1::Games::ReviewsController, type: :controller do
    describe "pagination configuration" do
      it "returns default 10 reviews per page when per_page not specified" do
        game, developer, genre = create_game_with_deps(title: "ReviewPagGame_#{SecureRandom.hex(4)}")
        reviews_data = []

        # Create 15 reviews from different users
        15.times do |i|
          gamer = User.create!(
            name: "Gamer #{i}",
            email: "gamer_pag_#{i}_#{SecureRandom.hex(4)}@example.com",
            password: "password123",
            role: :gamer
          )
          LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
          review = Review.create!(user: gamer, game: game, rating: rand(1..5), content: "Review #{i}")
          reviews_data << { review: review, gamer: gamer }
        end

        get :index, params: { game_id: game.id }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["reviews"].length).to eq(10)
        expect(json["meta"]["per_page"]).to eq(10)
        expect(json["meta"]["total_count"]).to eq(15)
        expect(json["meta"]["total_pages"]).to eq(2)
        expect(json["meta"]["current_page"]).to eq(1)

        # Cleanup
        reviews_data.each do |data|
          data[:review].delete
          LibraryEntry.where(user: data[:gamer]).delete_all
          data[:gamer].delete
        end
        game.delete
        developer.delete
        genre.delete
      end

      it "respects max 50 per_page for reviews" do
        game, developer, genre = create_game_with_deps(title: "MaxReviewGame_#{SecureRandom.hex(4)}")

        gamer = User.create!(
          name: "Gamer",
          email: "gamer_max_#{SecureRandom.hex(4)}@example.com",
          password: "password123",
          role: :gamer
        )
        LibraryEntry.create!(user: gamer, game: game, price_paid: game.price)
        review = Review.create!(user: gamer, game: game, rating: 5, content: "Great!")

        # Request 100 per page (should be capped at 50)
        get :index, params: { game_id: game.id, per_page: 100 }, format: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["meta"]["per_page"]).to eq(50)

        # Cleanup
        review.delete
        LibraryEntry.where(user: gamer).delete_all
        gamer.delete
        game.delete
        developer.delete
        genre.delete
      end
    end
  end
end
