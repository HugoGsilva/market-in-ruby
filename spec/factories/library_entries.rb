# frozen_string_literal: true

FactoryBot.define do
  factory :library_entry do
    association :user, factory: [ :user, :gamer ]
    association :game

    # price_paid is automatically set from game price in before_create callback
    # purchased_at is automatically set in before_create callback

    # Trait for specific price paid
    trait :with_price do
      transient do
        paid_amount { 1999 }
        paid_currency { "USD" }
      end

      after(:build) do |entry, evaluator|
        entry.price_paid = Money.new(evaluator.paid_amount, evaluator.paid_currency)
      end
    end

    # Trait for old purchase
    trait :old_purchase do
      after(:create) do |entry, evaluator|
        entry.update_column(:purchased_at, 1.year.ago)
      end
    end

    # Trait for recent purchase
    trait :recent_purchase do
      after(:create) do |entry, evaluator|
        entry.update_column(:purchased_at, 1.day.ago)
      end
    end
  end
end
