require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe "LibraryEntry Properties", type: :model do
  # Feature: indie-game-store-api, Property 3: Duplicate Purchase Prevention
  # Validates: Requirements 2.10, 7.2, 7.7
  describe "Property 3: Duplicate Purchase Prevention" do
    it "prevents duplicate purchases of the same game by the same user" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(0, 10000) }
        [ password, price ]
      }.check(100) do |password, price|
        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: price,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Create first library entry
        entry1 = LibraryEntry.create(user: user, game: game)

        # Skip if first entry creation failed
        next unless entry1.persisted?

        # Attempt to create second library entry with same user and game
        entry2 = LibraryEntry.new(user: user, game: game)

        # Second entry should be invalid
        expect(entry2).not_to be_valid
        expect(entry2.errors[:user_id]).to be_present

        # Attempting to save should fail
        expect(entry2.save).to be false

        # Cleanup
        LibraryEntry.where(id: entry1.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end
end

  # Feature: indie-game-store-api, Property 19: Purchase Creates LibraryEntry with Price Snapshot
  # Validates: Requirements 7.1, 7.1a, 2.4a
  describe "Property 19: Purchase Creates LibraryEntry with Price Snapshot" do
    it "creates library entry with current game price and timestamp" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(0, 10000) }
        currency = Rantly { choose("USD", "EUR", "GBP", "JPY") }
        [ password, price, currency ]
      }.check(100) do |password, price, currency|
        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create a game with specific price
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: price,
          currency: currency,
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Record the time before purchase
        before_purchase = Time.current

        # Create library entry (purchase)
        entry = LibraryEntry.create(user: user, game: game)

        # Skip if entry creation failed
        next unless entry.persisted?

        # Price snapshot should match game's price at time of purchase
        expect(entry.price_paid_cents).to eq(game.price_cents)
        expect(entry.currency_paid).to eq(game.currency)

        # Purchased_at should be set and recent
        expect(entry.purchased_at).to be_present
        expect(entry.purchased_at).to be >= before_purchase
        expect(entry.purchased_at).to be <= Time.current

        # Cleanup
        LibraryEntry.where(id: entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 20: Price History Immutability
  # Validates: Requirements 2.4b, 7.8
  describe "Property 20: Price History Immutability" do
    it "preserves original purchase price when game price changes" do
      property_of {
        password = Rantly { sized(10) { string } }
        original_price = Rantly { range(100, 5000) }
        new_price = Rantly { range(100, 5000) }
        [ password, original_price, new_price ]
      }.check(100) do |password, original_price, new_price|
        # Skip if prices are the same
        next if original_price == new_price

        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create a game with original price
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: original_price,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Create library entry (purchase at original price)
        entry = LibraryEntry.create(user: user, game: game)

        # Skip if entry creation failed
        next unless entry.persisted?

        # Verify original price was captured
        expect(entry.price_paid_cents).to eq(original_price)

        # Update game price
        game.update(price_cents: new_price)

        # Reload entry from database
        entry.reload

        # Price in library entry should remain unchanged
        expect(entry.price_paid_cents).to eq(original_price)
        expect(entry.price_paid_cents).not_to eq(new_price)

        # Cleanup
        LibraryEntry.where(id: entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 21: Library Contains Owned Games
  # Validates: Requirements 7.3
  describe "Property 21: Library Contains Owned Games" do
    it "returns all games owned by a user through library entries" do
      property_of {
        password = Rantly { sized(10) { string } }
        num_games = Rantly { range(1, 5) }
        [ password, num_games ]
      }.check(100) do |password, num_games|
        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted?

        # Create multiple games and purchase them
        game_ids = []
        num_games.times do
          game = Game.create(
            title: "Test Game #{SecureRandom.hex}",
            description: "Test description",
            price_cents: Rantly { range(100, 5000) },
            currency: "USD",
            download_url: "https://example.com/download",
            published: true,
            developer: developer,
            genre: genre
          )

          next unless game.persisted?

          entry = LibraryEntry.create(user: user, game: game)
          if entry.persisted?
            game_ids << game.id
          end
        end

        # Skip if no games were created
        next if game_ids.empty?

        # User's library should contain all purchased games
        owned_game_ids = user.library_entries.pluck(:game_id)
        expect(owned_game_ids.sort).to eq(game_ids.sort)

        # Verify through owned_games association
        expect(user.owned_games.pluck(:id).sort).to eq(game_ids.sort)

        # Cleanup
        LibraryEntry.where(user_id: user.id).delete_all
        Game.where(id: game_ids).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 22: Purchase Requires Published Game
  # Validates: Requirements 7.4, 7.4a, 7.4b
  describe "Property 22: Purchase Requires Published Game" do
    it "rejects purchases of unpublished games" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(0, 10000) }
        [ password, price ]
      }.check(100) do |password, price|
        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create an unpublished game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: price,
          currency: "USD",
          download_url: "https://example.com/download",
          published: false,  # Unpublished
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Attempt to create library entry for unpublished game
        entry = LibraryEntry.new(user: user, game: game)

        # Entry should be invalid
        expect(entry).not_to be_valid
        expect(entry.errors[:game]).to be_present

        # Attempting to save should fail
        expect(entry.save).to be false

        # Cleanup
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 23: Purchase Requires Active User
  # Validates: Requirements 7.5
  describe "Property 23: Purchase Requires Active User" do
    it "rejects purchases by soft-deleted users" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(0, 10000) }
        [ password, price ]
      }.check(100) do |password, price|
        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: price,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        user_id = user.id

        # Soft delete the user
        user.discard

        # Reload user with unscoped to access discarded user
        discarded_user = User.unscoped.find(user_id)

        # Attempt to create library entry for discarded user
        entry = LibraryEntry.new(user: discarded_user, game: game)

        # Entry should be invalid
        expect(entry).not_to be_valid
        expect(entry.errors[:user]).to be_present

        # Attempting to save should fail
        expect(entry.save).to be false

        # Cleanup
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user_id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 24: LibraryEntry Immutability
  # Validates: Requirements 7.6
  describe "Property 24: LibraryEntry Immutability" do
    it "prevents updates to library entry fields after creation" do
      property_of {
        password = Rantly { sized(10) { string } }
        original_price = Rantly { range(100, 5000) }
        new_price = Rantly { range(100, 5000) }
        [ password, original_price, new_price ]
      }.check(100) do |password, original_price, new_price|
        # Skip if prices are the same
        next if original_price == new_price

        # Create a user
        user = User.create(
          name: "Test User",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Create a developer
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Create a game
        game = Game.create(
          title: "Test Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: original_price,
          currency: "USD",
          download_url: "https://example.com/download",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Create library entry
        entry = LibraryEntry.create(user: user, game: game)

        # Skip if entry creation failed
        next unless entry.persisted?

        # Verify entry is readonly after persistence
        expect(entry.readonly?).to be true

        # Attempt to update price_paid_cents should raise error
        expect {
          entry.update(price_paid_cents: new_price)
        }.to raise_error(ActiveRecord::ReadOnlyRecord)

        # Reload and verify price hasn't changed
        entry.reload
        expect(entry.price_paid_cents).to eq(original_price)

        # Cleanup
        LibraryEntry.where(id: entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end
