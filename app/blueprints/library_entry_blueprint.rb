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

  # Include game with download_url (owner always has access via library)
  field :game do |entry|
    GameBlueprint.render_as_hash(entry.game, current_user: entry.user)
  end
end
