# frozen_string_literal: true

class RolePolicy < ApplicationPolicy
  def index?
    platform_admin? || organization_admin?
  end

  def show?
    platform_admin? || same_organization?
  end

  def create?
    platform_admin? || (organization_admin? && same_organization?)
  end

  def update?
    platform_admin? || (organization_admin? && same_organization?)
  end

  def destroy?
    return false if record.is_default? # Can't delete default roles
    platform_admin? || (organization_admin? && same_organization?)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if platform_admin?
        scope.all
      elsif user&.organization
        scope.where(organization: user.organization)
      else
        scope.none
      end
    end
  end
end