# frozen_string_literal: true

class GenrePolicy < ApplicationPolicy
  # Anyone can view the list of genres
  def index?
    true
  end

  # Anyone can view a specific genre
  def show?
    true
  end

  # Only admins can create genres
  def create?
    user&.admin?
  end

  # Only admins can update genres
  def update?
    user&.admin?
  end

  # Only admins can delete genres
  def destroy?
    user&.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # All genres are visible to everyone
      scope.all
    end
  end
end
