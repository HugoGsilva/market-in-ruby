# frozen_string_literal: true

FactoryBot.define do
  factory :game do
    title { Faker::Game.unique.title }
    description { Faker::Lorem.paragraph(sentence_count: 3) }
    price_cents { Faker::Number.between(from: 499, to: 5999) }
    currency { "USD" }
    download_url { Faker::Internet.url(host: "downloads.indiegamestore.com", path: "/games/#{SecureRandom.hex(8)}") }
    published { true }

    # Associations
    association :developer, factory: [ :user, :developer ]
    association :genre

    # Published/Unpublished traits
    trait :published do
      published { true }
    end

    trait :unpublished do
      published { false }
    end

    # Price variants
    trait :free do
      price_cents { 0 }
    end

    trait :cheap do
      price_cents { Faker::Number.between(from: 99, to: 499) }
    end

    trait :expensive do
      price_cents { Faker::Number.between(from: 4999, to: 9999) }
    end

    # Currency variants
    trait :in_eur do
      currency { "EUR" }
    end

    trait :in_brl do
      currency { "BRL" }
      price_cents { Faker::Number.between(from: 1990, to: 29990) }
    end

    # Trait for game with reviews
    trait :with_reviews do
      after(:create) do |game, evaluator|
        gamers = create_list(:user, 3, :gamer)
        gamers.each do |gamer|
          create(:library_entry, user: gamer, game: game)
          create(:review, user: gamer, game: game)
        end
      end
    end

    # Trait for game with library entries
    trait :with_owners do
      after(:create) do |game, evaluator|
        gamers = create_list(:user, 5, :gamer)
        gamers.each do |gamer|
          create(:library_entry, user: gamer, game: game)
        end
      end
    end
  end
end
