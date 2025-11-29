# frozen_string_literal: true

class ReviewBlueprint < Blueprinter::Base
  identifier :id

  fields :rating, :content, :created_at, :updated_at

  field :reviewer do |review|
    {
      id: review.user_id,
      name: review.reviewer_name
    }
  end
end
