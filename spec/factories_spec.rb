# frozen_string_literal: true

require "rails_helper"

RSpec.describe "FactoryBot Factories", type: :model do
  describe "User factory" do
    it "creates a valid gamer" do
      user = build(:user)
      expect(user).to be_valid
      expect(user.role).to eq("gamer")
    end

    it "creates a valid developer" do
      user = build(:user, :developer)
      expect(user).to be_valid
      expect(user.role).to eq("developer")
    end

    it "creates a valid admin" do
      user = build(:user, :admin)
      expect(user).to be_valid
      expect(user.role).to eq("admin")
    end

    it "creates a discarded user" do
      user = build(:user, :discarded)
      expect(user.discarded?).to be true
    end

    it "creates unique emails" do
      user1 = create(:user)
      user2 = create(:user)
      expect(user1.email).not_to eq(user2.email)
    end
  end

  describe "Genre factory" do
    it "creates a valid genre" do
      genre = build(:genre)
      expect(genre).to be_valid
    end

    it "creates unique names" do
      genre1 = create(:genre)
      genre2 = create(:genre)
      expect(genre1.name).not_to eq(genre2.name)
    end
  end

  describe "Game factory" do
    it "creates a valid published game" do
      game = build(:game)
      expect(game).to be_valid
      expect(game.published).to be true
    end

    it "creates an unpublished game" do
      game = build(:game, :unpublished)
      expect(game).to be_valid
      expect(game.published).to be false
    end

    it "creates a free game" do
      game = build(:game, :free)
      expect(game.price_cents).to eq(0)
    end

    it "creates a game with valid associations" do
      game = create(:game)
      expect(game.developer).to be_present
      expect(game.developer.developer?).to be true
      expect(game.genre).to be_present
    end
  end

  describe "LibraryEntry factory" do
    it "creates a valid library entry" do
      entry = build(:library_entry)
      expect(entry).to be_valid
    end

    it "creates entry with gamer user" do
      entry = create(:library_entry)
      expect(entry.user.gamer?).to be true
    end

    it "has published game" do
      entry = create(:library_entry)
      expect(entry.game.published?).to be true
    end
  end

  describe "Review factory" do
    it "creates a valid review" do
      review = create(:review)
      expect(review).to be_valid
    end

    it "creates review with rating between 1 and 5" do
      review = build(:review)
      expect(review.rating).to be_between(1, 5)
    end

    it "creates positive review" do
      review = build(:review, :positive)
      expect(review.rating).to be >= 4
    end

    it "creates negative review" do
      review = build(:review, :negative)
      expect(review.rating).to be <= 2
    end

    it "ensures user owns the game" do
      review = create(:review)
      expect(review.user.owns_game?(review.game)).to be true
    end
  end
end
