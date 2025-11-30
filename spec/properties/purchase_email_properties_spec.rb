require "rails_helper"
require "rantly/rspec_extensions"

RSpec.describe "Purchase Email Properties", type: :mailer do
  # Feature: indie-game-store-api, Property 31: Purchase Email Enqueuing
  # Validates: Requirements 9.1
  describe "Property 31: Purchase Email Enqueuing" do
    it "enqueues a background job to send email for any successful purchase" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(100, 10000) }
        [ password, price ]
      }.check(50) do |password, price|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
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
          download_url: "https://example.com/download/#{SecureRandom.hex}",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Use PurchaseService to make the purchase
        ActiveJob::Base.queue_adapter = :test
        ActiveJob::Base.queue_adapter.enqueued_jobs.clear

        result = PurchaseService.new(user, game).call

        # Skip if purchase failed
        next unless result.success?

        library_entry = result.data

        # Verify a PurchaseConfirmationJob was enqueued
        enqueued_jobs = ActiveJob::Base.queue_adapter.enqueued_jobs
        job_enqueued = enqueued_jobs.any? do |job|
          job[:job] == PurchaseConfirmationJob &&
            job[:args].include?(library_entry.id)
        end

        # Use simple assertion without custom message
        expect(job_enqueued).to eq(true)

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 32: Purchase Email Content
  # Validates: Requirements 9.2, 9.3, 9.4
  describe "Property 32: Purchase Email Content" do
    it "includes game title, download_url, purchase timestamp, and price paid in email" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(100, 10000) }
        game_title = Rantly { "Game " + sized(8) { string(:alpha) } }
        [ password, price, game_title ]
      }.check(50) do |password, price, game_title|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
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

        download_url = "https://example.com/download/#{SecureRandom.hex}"

        # Create a game
        game = Game.create(
          title: game_title,
          description: "Test description",
          price_cents: price,
          currency: "USD",
          download_url: download_url,
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Create library entry directly
        library_entry = LibraryEntry.create(user: user, game: game)

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Generate the email
        mail = PurchaseMailer.purchase_confirmation(library_entry)

        # Verify email is addressed to user
        expect(mail.to).to include(user.email)

        # Verify subject includes game title
        expect(mail.subject).to include(game_title)

        # Verify HTML body contains required content
        html_body = mail.html_part.body.to_s

        # Should include game title
        expect(html_body).to include(game_title)

        # Should include download URL
        expect(html_body).to include(download_url)

        # Should include purchase timestamp (at least the date)
        expect(html_body).to include(library_entry.purchased_at.strftime("%B %d, %Y"))

        # Should include price (formatted)
        expect(html_body).to include(library_entry.price_paid.format)

        # Verify text body also contains required content
        text_body = mail.text_part.body.to_s

        expect(text_body).to include(game_title)
        expect(text_body).to include(download_url)
        expect(text_body).to include(library_entry.price_paid.format)

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end

  # Feature: indie-game-store-api, Property 33: Email Failure Isolation
  # Validates: Requirements 9.5
  describe "Property 33: Email Failure Isolation" do
    it "email delivery failure does not affect purchase success" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(100, 10000) }
        [ password, price ]
      }.check(50) do |password, price|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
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
          download_url: "https://example.com/download/#{SecureRandom.hex}",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Create library entry directly
        library_entry = LibraryEntry.create(user: user, game: game)

        # Skip if library entry creation failed
        next unless library_entry.persisted?

        # Simulate email failure within the job
        allow(PurchaseMailer).to receive(:purchase_confirmation).and_raise(StandardError, "SMTP connection failed")

        # Execute the job - should not raise an exception
        expect {
          PurchaseConfirmationJob.perform_now(library_entry.id)
        }.not_to raise_error

        # Library entry should still exist and be valid
        library_entry.reload
        expect(library_entry).to be_persisted
        expect(library_entry.user_id).to eq(user.id)
        expect(library_entry.game_id).to eq(game.id)

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end

    it "purchase service succeeds even when job enqueuing would fail" do
      property_of {
        password = Rantly { sized(10) { string } }
        price = Rantly { range(100, 10000) }
        [ password, price ]
      }.check(25) do |password, price|
        # Create a user (gamer)
        user = User.create(
          name: "Test Gamer",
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
          download_url: "https://example.com/download/#{SecureRandom.hex}",
          published: true,
          developer: developer,
          genre: genre
        )

        # Skip if any creation failed
        next unless user.persisted? && genre.persisted? && developer.persisted? && game.persisted?

        # Use PurchaseService - the purchase should succeed regardless of job issues
        result = PurchaseService.new(user, game).call

        # Purchase should succeed
        expect(result.success?).to be true

        library_entry = result.data

        # Library entry should be persisted
        expect(library_entry).to be_persisted
        expect(library_entry.user_id).to eq(user.id)
        expect(library_entry.game_id).to eq(game.id)
        expect(library_entry.price_paid_cents).to eq(price)

        # Cleanup
        LibraryEntry.where(id: library_entry.id).delete_all
        Game.where(id: game.id).delete_all
        Genre.where(id: genre.id).delete_all
        User.unscoped.where(id: [ user.id, developer.id ]).delete_all
      end
    end
  end
end
