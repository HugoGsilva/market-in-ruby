# frozen_string_literal: true

class LibraryEntryBlueprint < Blueprinter::Base
  identifier :id

  field :purchased_at

  field :price_paid do |entry|
    {
      amount: entry.price_paid_cents,
      currency: entry.currency_paid,
      formatted: entry.price_paid.format
    }
  end

  association :game, blueprint: GameBlueprint do |entry, options|
    # Pass the user as current_user so GameBlueprint includes download_url
    options.merge(current_user: entry.user)
  end
end
