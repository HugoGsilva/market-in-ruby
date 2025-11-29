# frozen_string_literal: true

class GameBlueprint < Blueprinter::Base
  identifier :id

  fields :title, :description, :published, :created_at, :updated_at

  field :price do |game|
    {
      amount: game.price_cents,
      currency: game.currency,
      formatted: game.price.format
    }
  end

  association :genre, blueprint: GenreBlueprint
  association :developer, blueprint: UserBlueprint

  field :download_url, if: ->(field_name, game, options) { options[:current_user]&.owns_game?(game) } do |game, options|
    game.download_url
  end
end
