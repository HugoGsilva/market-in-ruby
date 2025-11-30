# frozen_string_literal: true

FactoryBot.define do
  factory :review do
    rating { Faker::Number.between(from: 1, to: 5) }
    content { Faker::Lorem.paragraph(sentence_count: 2) }

    association :user, factory: [ :user, :gamer ]
    association :game

    # Ensure user owns the game before creating review
    after(:build) do |review, evaluator|
      unless review.user.library_entries.exists?(game: review.game)
        create(:library_entry, user: review.user, game: review.game)
      end
    end

    # Rating traits
    trait :positive do
      rating { Faker::Number.between(from: 4, to: 5) }
      content { Faker::Lorem.paragraph(sentence_count: 2) + " Highly recommended!" }
    end

    trait :negative do
      rating { Faker::Number.between(from: 1, to: 2) }
      content { Faker::Lorem.paragraph(sentence_count: 2) + " Not recommended." }
    end

    trait :neutral do
      rating { 3 }
      content { Faker::Lorem.paragraph(sentence_count: 2) + " It's okay." }
    end

    # Content length traits
    trait :short_review do
      content { Faker::Lorem.sentence }
    end

    trait :long_review do
      content { Faker::Lorem.paragraphs(number: 5).join("\n\n") }
    end

    # Rating specific traits
    trait :five_stars do
      rating { 5 }
    end

    trait :one_star do
      rating { 1 }
    end
  end
end
