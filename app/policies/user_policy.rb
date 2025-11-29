# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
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
