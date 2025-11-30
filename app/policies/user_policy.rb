# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  # Only admins can list all users
  def index?
    user&.admin?
  end

  # Admins can view anyone, users can view themselves
  def show?
    user&.admin? || user&.id == record.id
  end

  # Admins can update anyone, users can update themselves
  def update?
    user&.admin? || user&.id == record.id
  end

  # Users can delete themselves, or admins can delete any user
  def destroy?
    user&.id == record.id || user&.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Only return active (non-discarded) users
      scope.kept
    end
  end
end
