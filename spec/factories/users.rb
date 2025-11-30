# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    password { "password123" }
    role { :gamer }

    # Role traits
    trait :gamer do
      role { :gamer }
    end

    trait :developer do
      role { :developer }
    end

    trait :admin do
      role { :admin }
    end

    # Soft delete trait
    trait :discarded do
      deleted_at { Time.current }
    end

    trait :soft_deleted do
      deleted_at { Time.current }
    end

    # Factory for developer with games
    trait :with_games do
      role { :developer }

      after(:create) do |user, evaluator|
        create_list(:game, 3, developer: user)
      end
    end

    # Factory for gamer with library
    trait :with_library do
      role { :gamer }

      after(:create) do |user, evaluator|
        games = create_list(:game, 3)
        games.each do |game|
          create(:library_entry, user: user, game: game)
        end
      end
    end
  end
end
