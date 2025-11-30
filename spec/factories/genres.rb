# frozen_string_literal: true

FactoryBot.define do
  factory :genre do
    name { Faker::Game.unique.genre }
    description { Faker::Lorem.paragraph(sentence_count: 2) }

    # Trait for genre with games
    trait :with_games do
      after(:create) do |genre, evaluator|
        create_list(:game, 3, genre: genre)
      end
    end
  end
end
