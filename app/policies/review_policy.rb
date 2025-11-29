# frozen_string_literal: true

class ReviewPolicy < ApplicationPolicy
  # Anyone can view reviews
  def index?
    true
  end

  # User must own the game to create a review
  # The Review model also validates this, but we check here for authorization
  def create?
    return false unless user
    user.owns_game?(record.game)
  end

  # Only the review owner can update their review
  def update?
    record.user_id == user&.id
  end

  # Review owner or admin can delete
  def destroy?
    record.user_id == user&.id || user&.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # All reviews are visible
      scope.all
    end
  end
end
