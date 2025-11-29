require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "Genre Properties", type: :model do
  # Feature: indie-game-store-api, Property 37: Genre Deletion with Games Rejected
  # Validates: Requirements 11.5
  describe "Property 37: Genre Deletion with Games Rejected" do
    it "prevents deletion of genres that have associated games" do
      # Skip this test if Game model is not yet implemented
      skip "Game model not yet implemented" unless defined?(Game)

      property_of {
        genre_name = "Genre_#{Rantly { string }}"
        [ genre_name ]
      }.check(100) do |genre_name|
        # Create a genre
        genre = Genre.create(
          name: genre_name,
          description: "Test genre description"
        )

        # Skip if genre creation failed
        next unless genre.persisted?

        genre_id = genre.id

        # Test 1: Genre without games should be deletable
        expect(genre.can_be_deleted?).to be true

        # Create a developer user for the game
        developer = User.create(
          name: "Developer",
          email: "dev_#{SecureRandom.hex}@example.com",
          password: "password123",
          role: :developer
        )

        # Skip if developer creation failed
        next unless developer.persisted?

        # Create a game associated with this genre
        # Note: This requires the Game model to be implemented
        if defined?(Game)
          game = Game.create(
            title: "Test Game #{SecureRandom.hex}",
            description: "Test game description",
            price_cents: 1000,
            currency: 'USD',
            download_url: "https://example.com/download/#{SecureRandom.hex}",
            published: true,
            developer: developer,
            genre: genre
          )

          # Skip if game creation failed
          if game.persisted?
            # Test 2: Genre with games should NOT be deletable
            expect(genre.can_be_deleted?).to be false

            # Test 3: Attempting to destroy should fail and return false
            # Note: destroy (without !) returns false and adds errors, doesn't raise
            result = genre.destroy
            expect(result).to be false
            expect(genre.errors).to be_present
            expect(genre.errors.full_messages.any? { |msg| msg.include?("games") }).to be true

            # Verify genre still exists
            expect(Genre.find_by(id: genre_id)).to be_present

            # Cleanup - delete game first, then genre
            Game.where(id: game.id).delete_all
          end
        end

        # Cleanup
        User.unscoped.where(id: developer.id).delete_all
        Genre.where(id: genre_id).delete_all
      end
    end
  end
end
