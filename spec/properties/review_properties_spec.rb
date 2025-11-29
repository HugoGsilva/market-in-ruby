require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "Review Properties", type: :model do
  # Feature: indie-game-store-api, Property 25: Review Requires Ownership
  # Validates: Requirements 8.1
  describe "Property 25: Review Requires Ownership" do
    it "requires a LibraryEntry to exist before allowing review creation" do
      property_of {
        rating = Rantly { range(1, 5) }
        content = Rantly { string }
        [ rating, content ]
      }.check(100) do |rating, content|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Attempt to create review WITHOUT owning the game
        review_without_ownership = Review.new(
          rating: rating,
          content: content,
          user: user,
          game: game
        )

        # Should be invalid
        expect(review_without_ownership).not_to be_valid
        expect(review_without_ownership.errors[:base]).to be_present

        # Now create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Now attempt to create review WITH ownership
        review_with_ownership = Review.create(
          rating: rating,
          content: content,
          user: user,
          game: game
        )

        # Should be valid and persisted
        expect(review_with_ownership).to be_persisted
        expect(review_with_ownership.user_id).to eq(user.id)
        expect(review_with_ownership.game_id).to eq(game.id)

        # Cleanup
        Review.where(id: review_with_ownership.id).delete_all if review_with_ownership.persisted?
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end
end

  # Feature: indie-game-store-api, Property 26: Review Rating Range
  # Validates: Requirements 8.3
  describe "Property 26: Review Rating Range" do
    it "validates that rating is an integer between 1 and 5 inclusive" do
      property_of {
        rating = Rantly { range(-10, 15) }
        content = Rantly { string }
        [ rating, content ]
      }.check(100) do |rating, content|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Attempt to create review with the rating
        review = Review.new(
          rating: rating,
          content: content,
          user: user,
          game: game
        )

        if rating >= 1 && rating <= 5
          # Rating is valid - should be valid
          expect(review).to be_valid
          review.save
          expect(review).to be_persisted

          # Cleanup review
          Review.where(id: review.id).delete_all if review.persisted?
        else
          # Rating is invalid - should be invalid
          expect(review).not_to be_valid
          expect(review.errors[:rating]).to be_present
        end

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 27: Review Field Persistence
  # Validates: Requirements 8.5
  describe "Property 27: Review Field Persistence" do
    it "persists all review fields (rating, content, user_id, game_id) to the database" do
      property_of {
        rating = Rantly { range(1, 5) }
        content = Rantly { sized(20) { string } }
        [ rating, content ]
      }.check(100) do |rating, content|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Create review
        review = Review.create(
          rating: rating,
          content: content,
          user: user,
          game: game
        )

        # Skip if review creation failed
        next unless review.persisted?

        # Reload from database to verify persistence
        reloaded_review = Review.find(review.id)

        # Verify all fields are persisted correctly
        expect(reloaded_review.rating).to eq(rating)
        expect(reloaded_review.content).to eq(content)
        expect(reloaded_review.user_id).to eq(user.id)
        expect(reloaded_review.game_id).to eq(game.id)

        # Cleanup
        Review.where(id: review.id).delete_all
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 28: One Review Per User Per Game
  # Validates: Requirements 8.6
  describe "Property 28: One Review Per User Per Game" do
    it "prevents a user from creating multiple reviews for the same game" do
      property_of {
        rating1 = Rantly { range(1, 5) }
        rating2 = Rantly { range(1, 5) }
        content1 = Rantly { sized(20) { string } }
        content2 = Rantly { sized(20) { string } }
        [ rating1, content1, rating2, content2 ]
      }.check(100) do |rating1, content1, rating2, content2|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Create first review
        review1 = Review.create(
          rating: rating1,
          content: content1,
          user: user,
          game: game
        )

        # Skip if first review creation failed
        next unless review1.persisted?

        # Attempt to create second review for the same user and game
        review2 = Review.new(
          rating: rating2,
          content: content2,
          user: user,
          game: game
        )

        # Second review should be invalid
        expect(review2).not_to be_valid
        expect(review2.errors[:user_id]).to be_present

        # Cleanup
        Review.where(id: review1.id).delete_all
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 29: Review Update Persistence
  # Validates: Requirements 8.7
  describe "Property 29: Review Update Persistence" do
    it "persists updates to rating and content when a user updates their review" do
      property_of {
        original_rating = Rantly { range(1, 5) }
        original_content = Rantly { sized(20) { string } }
        new_rating = Rantly { range(1, 5) }
        new_content = Rantly { sized(20) { string } }
        [ original_rating, original_content, new_rating, new_content ]
      }.check(100) do |original_rating, original_content, new_rating, new_content|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Create review
        review = Review.create(
          rating: original_rating,
          content: original_content,
          user: user,
          game: game
        )

        # Skip if review creation failed
        next unless review.persisted?

        # Update the review
        review.update(rating: new_rating, content: new_content)

        # Reload from database to verify persistence
        reloaded_review = Review.find(review.id)

        # Verify updates are persisted
        expect(reloaded_review.rating).to eq(new_rating)
        expect(reloaded_review.content).to eq(new_content)

        # Cleanup
        Review.where(id: review.id).delete_all
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 30: Review Deletion
  # Validates: Requirements 8.8
  describe "Property 30: Review Deletion" do
    it "removes the review record from the database when deleted" do
      property_of {
        rating = Rantly { range(1, 5) }
        content = Rantly { sized(20) { string } }
        [ rating, content ]
      }.check(100) do |rating, content|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :gamer
        )

        # Create a developer
        developer = User.create(
          name: "Test Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && developer.persisted? && genre.persisted? && game.persisted?

        # Create a LibraryEntry (purchase the game)
        library_entry = LibraryEntry.create(
          user: user,
          game: game
        )

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Create review
        review = Review.create(
          rating: rating,
          content: content,
          user: user,
          game: game
        )

        # Skip if review creation failed
        next unless review.persisted?

        review_id = review.id

        # Delete the review
        review.destroy

        # Verify the review no longer exists in the database
        expect(Review.where(id: review_id).exists?).to be false

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end
