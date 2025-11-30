# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :id

  fields :created_at

  field :name do |user|
    user.anonymized_name
  end

  field :email do |user, options|
    current_user = options[:current_user]
    if current_user&.id == user.id || current_user&.admin?
      user.masked_email
    end
  end

  field :role do |user, options|
    user.role if options[:include_role]
  end

  # Minimal view for authentication response
  view :minimal do
    identifier :id
    field :email do |user|
      user.email
    end
    field :role
    field :name
  end
end
