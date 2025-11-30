require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "Game Properties", type: :model do
  # Feature: indie-game-store-api, Property 9: Developer Game Association
  # Validates: Requirements 4.8, 6.1
  describe "Property 9: Developer Game Association" do
    it "associates game with the creating developer's user_id" do
      property_of {
        password = Rantly { sized(10) { string } }
        title = Rantly { string }
        price = Rantly { range(0, 10000) }
        [ password, title, price ]
      }.check(100) do |password, title, price|
        # Create a developer user
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create a game
        game = Game.create(
          title: title.empty? ? "Test Game" : title,
          description: "Test description",
          price_cents: price,
          currency: 'USD',
          download_url: "https://example.com/download",
          developer: developer,
          genre: genre
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Game's developer_id must equal the creating developer's user_id
        expect(game.developer_id).to eq(developer.id)
        expect(game.developer).to eq(developer)

        # Cleanup
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 10: Game Unpublish
  # Validates: Requirements 4.3, 6.4
  describe "Property 10: Game Unpublish" do
    it "sets published flag to false when unpublishing a game" do
      property_of {
        password = Rantly { sized(10) { string } }
        title = Rantly { string }
        price = Rantly { range(0, 10000) }
        [ password, title, price ]
      }.check(100) do |password, title, price|
        # Create a developer user
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create a game (should be published by default)
        game = Game.create(
          title: title.empty? ? "Test Game" : title,
          description: "Test description",
          price_cents: price,
          currency: 'USD',
          download_url: "https://example.com/download",
          developer: developer,
          genre: genre
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Game should be published by default
        expect(game.published).to be true

        # Unpublish the game
        game.unpublish!

        # Game should now be unpublished
        expect(game.published).to be false

        # Reload from database to verify persistence
        game.reload
        expect(game.published).to be false

        # Cleanup
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 11: Published Games Only in Listings
  # Validates: Requirements 4.3a, 6.5, 6.5a
  describe "Property 11: Published Games Only in Listings" do
    it "returns only published games in listings with associations" do
      property_of {
        num_games = Rantly { range(2, 5) }
        password = Rantly { sized(10) { string } }
        [ num_games, password ]
      }.check(100) do |num_games, password|
        # Create a developer user
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create mix of published and unpublished games
        published_games = []
        unpublished_games = []

        num_games.times do |i|
          game = Game.create(
            title: "Game #{i} #{SecureRandom.hex}",
            description: "Test description",
            price_cents: 1000,
            currency: 'USD',
            download_url: "https://example.com/download",
            developer: developer,
            genre: genre,
            published: i.even? # Alternate between published and unpublished
          )

          if game.persisted?
            if game.published?
              published_games << game
            else
              unpublished_games << game
            end
          end
        end

        # Query for published games only
        listed_games = Game.published.includes(:genre, :developer)

        # All returned games must be published
        listed_games.each do |game|
          expect(game.published).to be true
        end

        # All published games should be in the listing
        published_games.each do |game|
          expect(listed_games.map(&:id)).to include(game.id)
        end

        # No unpublished games should be in the listing
        unpublished_games.each do |game|
          expect(listed_games.map(&:id)).not_to include(game.id)
        end

        # Verify associations are loaded (no N+1)
        listed_games.each do |game|
          expect(game.association(:genre).loaded?).to be true
          expect(game.association(:developer).loaded?).to be true
        end

        # Cleanup
        Game.where(developer_id: developer.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 15: Game Update Persistence
  # Validates: Requirements 6.2
  describe "Property 15: Game Update Persistence" do
    it "persists game updates to the database" do
      property_of {
        password = Rantly { sized(10) { string } }
        title1 = Rantly { string }
        title2 = Rantly { string }
        price1 = Rantly { range(0, 10000) }
        price2 = Rantly { range(0, 10000) }
        [ password, title1, title2, price1, price2 ]
      }.check(100) do |password, title1, title2, price1, price2|
        # Create a developer user
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create a game
        game = Game.create(
          title: title1.empty? ? "Original Title" : title1,
          description: "Original description",
          price_cents: price1,
          currency: 'USD',
          download_url: "https://example.com/download",
          developer: developer,
          genre: genre
        )

        # Skip if game creation failed
        next unless game.persisted?

        game_id = game.id

        # Update the game
        new_title = title2.empty? ? "Updated Title" : title2
        game.update(title: new_title, price_cents: price2)

        # Reload from database to verify persistence
        game.reload
        expect(game.title).to eq(new_title)
        expect(game.price_cents).to eq(price2)

        # Also verify by fetching fresh from database
        fresh_game = Game.find(game_id)
        expect(fresh_game.title).to eq(new_title)
        expect(fresh_game.price_cents).to eq(price2)

        # Cleanup
        Game.where(id: game_id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 18: Unpublished Game Visibility
  # Validates: Requirements 6.9, 6.10
  describe "Property 18: Unpublished Game Visibility" do
    it "restricts unpublished game visibility to owners, developers, and admins" do
      property_of {
        password = Rantly { sized(10) { string } }
        password
      }.check(100) do |password|
        # Create users with different roles
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        owner = User.create(
          name: "Owner",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        non_owner = User.create(
          name: "Non-Owner",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        admin = User.create(
          name: "Admin",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :admin
        )

        # Skip if user creation failed
        next unless developer.persisted? && owner.persisted? && non_owner.persisted? && admin.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create an unpublished game
        game = Game.create(
          title: "Unpublished Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: 'USD',
          download_url: "https://example.com/download",
          developer: developer,
          genre: genre,
          published: false
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Create a library entry for the owner (simulate purchase)
        # Note: We'll need to temporarily set published to true to create the entry
        game.update(published: true)
        library_entry = LibraryEntry.create(user: owner, game: game)
        game.update(published: false)

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Unpublished game should be visible to developer (owner of game)
        expect(game.visible_to?(developer)).to be true

        # Unpublished game should be visible to owner (has library entry)
        expect(game.visible_to?(owner)).to be true

        # Unpublished game should be visible to admin
        expect(game.visible_to?(admin)).to be true

        # Unpublished game should NOT be visible to non-owner
        expect(game.visible_to?(non_owner)).to be false

        # Unpublished game should NOT be visible to nil user
        expect(game.visible_to?(nil)).to be false

        # Published game should be visible to everyone
        game.update(published: true)
        expect(game.visible_to?(developer)).to be true
        expect(game.visible_to?(owner)).to be true
        expect(game.visible_to?(admin)).to be true
        expect(game.visible_to?(non_owner)).to be true
        expect(game.visible_to?(nil)).to be true

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ developer.id, owner.id, non_owner.id, admin.id ]).delete_all
      end
    end
  end
end

  # Feature: indie-game-store-api, Property 34: Unpublish Preserves Associations
  # Validates: Requirements 10.1, 11.1
  describe "Property 34: Unpublish Preserves Associations" do
    it "preserves LibraryEntry and Review records when game is unpublished" do
      property_of {
        password = Rantly { sized(10) { string } }
        # Generate 1-3 library entries and reviews
        num_users = Rantly { range(1, 3) }
        [ password, num_users ]
      }.check(100) do |password, num_users|
        # Create a developer user
        developer = User.create(
          name: "Developer",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create a game
        game = Game.create(
          title: "Game #{SecureRandom.hex}",
          description: "Test description",
          price_cents: 1000,
          currency: 'USD',
          download_url: "https://example.com/download",
          developer: developer,
          genre: genre,
          published: true
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Create multiple users with library entries and reviews
        user_ids = []
        library_entry_ids = []
        review_ids = []

        num_users.times do |i|
          user = User.create(
            name: "User #{i}",
            email: "#{SecureRandom.hex}@example.com",
            password: password,
            role: :gamer
          )
          next unless user.persisted?
          user_ids << user.id

          # Create library entry
          library_entry = LibraryEntry.create(
            user: user,
            game: game,
            purchased_at: Time.current,
            price_paid_cents: game.price_cents,
            currency_paid: game.currency
          )
          library_entry_ids << library_entry.id if library_entry.persisted?

          # Create review
          review = Review.create(
            user: user,
            game: game,
            rating: 5,
            content: "Great game!"
          )
          review_ids << review.id if review.persisted?
        end

        # Skip if no entries were created
        next if library_entry_ids.empty? && review_ids.empty?

        # Count associations before unpublish
        library_entries_before = LibraryEntry.where(game_id: game.id).count
        reviews_before = Review.where(game_id: game.id).count

        expect(library_entries_before).to be > 0
        expect(reviews_before).to be > 0

        # Unpublish the game
        game.unpublish!
        expect(game.published).to be false

        # Verify LibraryEntry records are preserved
        library_entries_after = LibraryEntry.where(game_id: game.id).count
        expect(library_entries_after).to eq(library_entries_before)

        # Verify Review records are preserved
        reviews_after = Review.where(game_id: game.id).count
        expect(reviews_after).to eq(reviews_before)

        # Verify all specific library entries still exist
        library_entry_ids.each do |entry_id|
          entry = LibraryEntry.find(entry_id)
          expect(entry).to be_present
          expect(entry.game_id).to eq(game.id)
        end

        # Verify all specific reviews still exist
        review_ids.each do |review_id|
          review = Review.find(review_id)
          expect(review).to be_present
          expect(review.game_id).to eq(game.id)
        end

        # Cleanup
        Review.where(id: review_ids).delete_all
        LibraryEntry.where(id: library_entry_ids).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: user_ids + [ developer.id ]).delete_all
      end
    end
  end
