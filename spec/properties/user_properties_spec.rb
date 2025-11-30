require 'rails_helper'
require 'rantly/rspec_extensions'

RSpec.describe "User Properties", type: :model do
  # Feature: indie-game-store-api, Property 1: Email Uniqueness
  # Validates: Requirements 2.1a
  describe "Property 1: Email Uniqueness" do
    it "prevents duplicate emails for active users" do
      property_of {
        email = "#{Rantly { string }.downcase}@example.com"
        password = Rantly { sized(10) { string } }
        [ email, password ]
      }.check(100) do |email, password|
        # Create first user with this email
        user1 = User.create(
          name: "User 1",
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if first user creation failed for other reasons
        next unless user1.persisted?

        # Attempt to create second user with same email
        user2 = User.new(
          name: "User 2",
          email: email,
          password: password,
          role: :developer
        )

        expect(user2).not_to be_valid
        expect(user2.errors[:email]).to be_present

        # Cleanup - delete directly from database to avoid association checks
        User.unscoped.where(id: user1.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 2: Password Hashing
  # Validates: Requirements 2.1b
  describe "Property 2: Password Hashing" do
    it "hashes passwords before storage and never stores plain text" do
      property_of {
        password = Rantly { sized(10) { string } }
        password
      }.check(100) do |password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless user.persisted?

        # Password digest must not equal plain text password
        expect(user.password_digest).not_to eq(password)

        # Password digest must be present
        expect(user.password_digest).to be_present

        # User should be able to authenticate with the password
        expect(user.authenticate(password)).to eq(user)

        # User should not authenticate with wrong password
        expect(user.authenticate("wrong_password")).to be_falsey

        # Cleanup
        User.unscoped.where(id: user.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 4: Soft Delete Preservation
  # Validates: Requirements 3.1
  describe "Property 4: Soft Delete Preservation" do
    it "sets deleted_at timestamp without removing the record" do
      property_of {
        password = Rantly { sized(10) { string } }
        password
      }.check(100) do |password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless user.persisted?

        user_id = user.id

        # Soft delete the user
        user.discard

        # User should be marked as discarded
        expect(user.discarded?).to be true
        expect(user.deleted_at).to be_present

        # Record should still exist in database (using unscoped)
        deleted_user = User.unscoped.find_by(id: user_id)
        expect(deleted_user).to be_present
        expect(deleted_user.deleted_at).to be_present

        # Cleanup
        User.unscoped.where(id: user_id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 5: Soft-Deleted Authentication Rejection
  # Validates: Requirements 3.2
  describe "Property 5: Soft-Deleted Authentication Rejection" do
    it "rejects authentication attempts from soft-deleted users" do
      property_of {
        password = Rantly { sized(10) { string } }
        role = Rantly { choose(:gamer, :developer, :admin) }
        [ password, role ]
      }.check(100) do |password, role|
        email = "#{SecureRandom.hex}@example.com"

        # Create a user
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: role
        )

        # Skip if user creation failed
        next unless user.persisted?

        user_id = user.id

        # Generate JWT for the user before soft delete
        token = JwtService.encode(user.id, user.role)

        # Verify token works before soft delete
        env = {
          'REQUEST_METHOD' => 'GET',
          'PATH_INFO' => '/api/v1/games',
          'HTTP_AUTHORIZATION' => "Bearer #{token}"
        }

        app = ->(env) { [ 200, {}, [ 'OK' ] ] }
        middleware = JwtAuthenticationMiddleware.new(app)

        # Should work before soft delete
        status, headers, body = middleware.call(env)
        expect(status).to eq(200)
        expect(env['current_user']).to eq(user)

        # Soft delete the user
        user.discard

        # Create new request with same token
        env2 = {
          'REQUEST_METHOD' => 'GET',
          'PATH_INFO' => '/api/v1/games',
          'HTTP_AUTHORIZATION' => "Bearer #{token}"
        }

        # Should reject with 401 after soft delete
        status2, headers2, body2 = middleware.call(env2)
        expect(status2).to eq(401)
        expect(env2['current_user']).to be_nil

        # Parse response body to verify error message
        response_body = JSON.parse(body2.first)
        expect(response_body['status']).to eq(401)
        expect(response_body['message']).to be_present

        # Cleanup
        User.unscoped.where(id: user_id).delete_all
      end
    end
  end
end

  # Feature: indie-game-store-api, Property 6: Soft-Deleted User Exclusion
  # Validates: Requirements 3.3
  describe "Property 6: Soft-Deleted User Exclusion" do
    it "excludes soft-deleted users from default queries" do
      property_of {
        password = Rantly { sized(10) { string } }
        password
      }.check(100) do |password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless user.persisted?

        user_id = user.id

        # User should be found with default scope
        expect(User.find_by(id: user_id)).to be_present

        # Soft delete the user
        user.discard

        # User should NOT be found with default scope
        expect(User.find_by(id: user_id)).to be_nil

        # User should still be found with unscoped
        expect(User.unscoped.find_by(id: user_id)).to be_present

        # Cleanup
        User.unscoped.where(id: user_id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 7: Soft-Deleted User Anonymization
  # Validates: Requirements 3.4, 3.4a, 3.6, 8.9a
  describe "Property 7: Soft-Deleted User Anonymization" do
    it "shows anonymized data for soft-deleted users" do
      property_of {
        name = Rantly { string }
        password = Rantly { sized(10) { string } }
        [ name, password ]
      }.check(100) do |name, password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.create(
          name: name,
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless user.persisted?

        user_id = user.id

        # Before soft delete, should show real name and email
        expect(user.anonymized_name).to eq(name)
        expect(user.masked_email).to eq(email)

        # Soft delete the user
        user.discard

        # After soft delete, should show anonymized data
        expect(user.anonymized_name).to eq("Deleted User")
        expect(user.masked_email).to eq("[masked]")

        # Reload from database and verify
        deleted_user = User.unscoped.find(user_id)
        expect(deleted_user.anonymized_name).to eq("Deleted User")
        expect(deleted_user.masked_email).to eq("[masked]")

        # Cleanup
        User.unscoped.where(id: user_id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 8: Role Assignment
  # Validates: Requirements 4.1
  describe "Property 8: Role Assignment" do
    it "assigns exactly one role from the valid set" do
      property_of {
        role = Rantly { choose(:gamer, :developer, :admin) }
        password = Rantly { sized(10) { string } }
        [ role, password ]
      }.check(100) do |role, password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: role
        )

        # Skip if user creation failed
        next unless user.persisted?

        # User should have the assigned role
        expect(user.role).to eq(role.to_s)

        # Role should be one of the valid values
        expect([ :gamer, :developer, :admin ].map(&:to_s)).to include(user.role)

        # Verify role methods work
        case role
        when :gamer
          expect(user.gamer?).to be true
          expect(user.developer?).to be false
          expect(user.admin?).to be false
        when :developer
          expect(user.gamer?).to be false
          expect(user.developer?).to be true
          expect(user.admin?).to be false
        when :admin
          expect(user.gamer?).to be false
          expect(user.developer?).to be false
          expect(user.admin?).to be true
        end

        # Cleanup
        User.unscoped.where(id: user.id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 40: Password Minimum Length
  # Validates: Requirements 13.11
  describe "Property 40: Password Minimum Length" do
    it "rejects passwords shorter than 8 characters" do
      property_of {
        # Generate password length between 1 and 15 characters
        length = Rantly { range(1, 15) }
        password = Rantly { sized(length) { string } }
        [ length, password ]
      }.check(100) do |length, password|
        email = "#{SecureRandom.hex}@example.com"
        user = User.new(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        if length < 8
          # Password too short - should be invalid
          expect(user).not_to be_valid
          expect(user.errors[:password]).to be_present
        else
          # Password long enough - should be valid (if it passes other validations)
          user.save
          if user.persisted?
            expect(user.password_digest).to be_present
            # Cleanup
            User.unscoped.where(id: user.id).delete_all
          end
        end
      end
    end
  end

  # Feature: indie-game-store-api, Property 35: Soft-Deleted Developer Game Unpublishing
  # Validates: Requirements 11.2
  describe "Property 35: Soft-Deleted Developer Game Unpublishing" do
    it "unpublishes all games when a developer is soft-deleted" do
      property_of {
        password = Rantly { sized(10) { string } }
        # Generate 1-5 games for the developer
        num_games = Rantly { range(1, 5) }
        [ password, num_games ]
      }.check(100) do |password, num_games|
        email = "#{SecureRandom.hex}@example.com"

        # Create a developer user
        developer = User.create(
          name: "Developer User",
          email: email,
          password: password,
          role: :developer
        )

        # Skip if user creation failed
        next unless developer.persisted?

        developer_id = developer.id

        # Create a genre for the games
        genre = Genre.create(name: "Genre #{SecureRandom.hex}", description: "Test genre")
        next unless genre.persisted?

        # Create multiple games for this developer
        game_ids = []
        num_games.times do |i|
          game = Game.create(
            title: "Game #{i} #{SecureRandom.hex}",
            description: "Test game #{i}",
            price_cents: 1000,
            currency: 'USD',
            download_url: "https://example.com/game#{i}",
            published: true,
            developer_id: developer_id,
            genre_id: genre.id
          )
          game_ids << game.id if game.persisted?
        end

        # Skip if no games were created
        next if game_ids.empty?

        # All games should be published before soft delete
        game_ids.each do |game_id|
          game = Game.find(game_id)
          expect(game.published).to be true
        end

        # Soft delete the developer using UserDeletionService
        service = UserDeletionService.new(developer)
        result = service.call

        expect(result.success?).to be true

        # Manually trigger the cleanup job (simulating async execution)
        # The after_discard callback enqueues this job, but in tests we call it directly
        UserCleanupJob.new.perform(developer_id)

        # All games should now be unpublished
        game_ids.each do |game_id|
          game = Game.find(game_id)
          expect(game.published).to be false
        end

        # Cleanup
        Game.where(id: game_ids).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: developer_id).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 36: Soft Delete Preserves User Associations
  # Validates: Requirements 11.3, 11.4
  describe "Property 36: Soft Delete Preserves User Associations" do
    it "preserves LibraryEntry and Review records when user is soft-deleted" do
      property_of {
        password = Rantly { sized(10) { string } }
        # Generate 1-3 library entries and reviews
        num_entries = Rantly { range(1, 3) }
        [ password, num_entries ]
      }.check(100) do |password, num_entries|
        email = "#{SecureRandom.hex}@example.com"

        # Create a user
        user = User.create(
          name: "Test User",
          email: email,
          password: password,
          role: :gamer
        )

        # Skip if user creation failed
        next unless user.persisted?

        user_id = user.id

        # Create a developer for the games
        dev_email = "#{SecureRandom.hex}@example.com"
        developer = User.create(
          name: "Developer",
          email: dev_email,
          password: password,
          role: :developer
        )
        next unless developer.persisted?

        # Create a genre for the games
        genre = Genre.create(name: "Genre #{SecureRandom.hex}", description: "Test genre")
        next unless genre.persisted?

        # Create games, library entries, and reviews
        library_entry_ids = []
        review_ids = []

        num_entries.times do |i|
          # Create a game
          game = Game.create(
            title: "Game #{i} #{SecureRandom.hex}",
            description: "Test game #{i}",
            price_cents: 1000,
            currency: 'USD',
            download_url: "https://example.com/game#{i}",
            published: true,
            developer_id: developer.id,
            genre_id: genre.id
          )
          next unless game.persisted?

          # Create library entry
          library_entry = LibraryEntry.create(
            user_id: user_id,
            game_id: game.id,
            purchased_at: Time.current,
            price_paid_cents: game.price_cents,
            currency_paid: game.currency
          )
          library_entry_ids << library_entry.id if library_entry.persisted?

          # Create review
          review = Review.create(
            user_id: user_id,
            game_id: game.id,
            rating: 5,
            content: "Great game!"
          )
          review_ids << review.id if review.persisted?
        end

        # Skip if no entries were created
        next if library_entry_ids.empty? && review_ids.empty?

        # Verify associations exist before soft delete
        library_entry_ids.each do |entry_id|
          entry = LibraryEntry.find(entry_id)
          expect(entry.user_id).to eq(user_id)
        end

        review_ids.each do |review_id|
          review = Review.find(review_id)
          expect(review.user_id).to eq(user_id)
        end

        # Soft delete the user using UserDeletionService
        service = UserDeletionService.new(user)
        result = service.call

        expect(result.success?).to be true

        # Verify user is soft-deleted
        expect(User.find_by(id: user_id)).to be_nil
        deleted_user = User.unscoped.find(user_id)
        expect(deleted_user.discarded?).to be true

        # Verify LibraryEntry records are preserved with intact foreign keys
        library_entry_ids.each do |entry_id|
          entry = LibraryEntry.find(entry_id)
          expect(entry).to be_present
          expect(entry.user_id).to eq(user_id)
        end

        # Verify Review records are preserved with intact foreign keys
        review_ids.each do |review_id|
          review = Review.find(review_id)
          expect(review).to be_present
          expect(review.user_id).to eq(user_id)
        end

        # Cleanup
        Review.where(id: review_ids).delete_all
        LibraryEntry.where(id: library_entry_ids).delete_all
        Game.where(developer_id: developer.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user_id, developer.id ]).delete_all
      end
    end
  end
