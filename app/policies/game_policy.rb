# frozen_string_literal: true

class GamePolicy < ApplicationPolicy
  # Anyone can view the list of games
  def index?
    true
  end

  # Show is controlled by Game#visible_to? method
  # This policy just checks if user can attempt to view
  def show?
    record.visible_to?(user)
  end

  # Only developers and admins can create games
  def create?
    user&.developer? || user&.admin?
  end

  # Only the game's developer or an admin can update it
  def update?
    user&.admin? || (user&.developer? && record.developer_id == user.id)
  end

  # Only admins can destroy (unpublish) games
  def destroy?
    user&.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Return only published games for public listings
      scope.published
    end
  end
end
