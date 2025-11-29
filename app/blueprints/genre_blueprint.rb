# frozen_string_literal: true

class GenreBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :description
end
