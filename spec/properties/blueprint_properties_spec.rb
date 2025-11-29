# frozen_string_literal: true

require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "Blueprint Properties", type: :model do
  # Feature: indie-game-store-api, Property 16: Download URL Exclusion in Listings
  # Validates: Requirements 6.6
  describe "Property 16: Download URL Exclusion in Listings" do
    it "excludes download_url from game listings when no current_user context" do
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
          download_url: "https://example.com/download/#{SecureRandom.hex}",
          developer: developer,
          genre: genre,
          published: true
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Serialize game without current_user (as in public listings)
        serialized = GameBlueprint.render_as_hash(game)

        # download_url should NOT be present in the serialized output
        expect(serialized).not_to have_key(:download_url)
        expect(serialized[:download_url]).to be_nil

        # Other fields should be present
        expect(serialized[:id]).to eq(game.id)
        expect(serialized[:title]).to eq(game.title)
        expect(serialized[:description]).to eq(game.description)
        expect(serialized[:published]).to eq(game.published)

        # Cleanup
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 17: Download URL Visibility Based on Ownership
  # Validates: Requirements 6.7, 6.8
  describe "Property 17: Download URL Visibility Based on Ownership" do
    it "includes download_url only when current_user owns the game" do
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

        # Create an owner user (who will purchase the game)
        owner = User.create(
          name: "Owner",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Create a non-owner user
        non_owner = User.create(
          name: "Non-Owner",
          email: "#{SecureRandom.hex}@example.com",
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless developer.persisted? && owner.persisted? && non_owner.persisted?

        # Create a genre
        genre = Genre.create(
          name: "Genre #{SecureRandom.hex}",
          description: "Test genre"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        # Create a game
        download_url = "https://example.com/download/#{SecureRandom.hex}"
        game = Game.create(
          title: title.empty? ? "Test Game" : title,
          description: "Test description",
          price_cents: price,
          currency: 'USD',
          download_url: download_url,
          developer: developer,
          genre: genre,
          published: true
        )

        # Skip if game creation failed
        next unless game.persisted?

        # Create a library entry for the owner (simulate purchase)
        library_entry = LibraryEntry.create(user: owner, game: game)

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Serialize game with owner as current_user
        serialized_for_owner = GameBlueprint.render_as_hash(game, current_user: owner)

        # download_url SHOULD be present for owner
        expect(serialized_for_owner[:download_url]).to eq(download_url)

        # Serialize game with non-owner as current_user
        serialized_for_non_owner = GameBlueprint.render_as_hash(game, current_user: non_owner)

        # download_url should NOT be present for non-owner
        expect(serialized_for_non_owner[:download_url]).to be_nil

        # Serialize game without current_user
        serialized_without_user = GameBlueprint.render_as_hash(game)

        # download_url should NOT be present without user
        expect(serialized_without_user[:download_url]).to be_nil

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ developer.id, owner.id, non_owner.id ]).delete_all
      end
    end
  end
end
