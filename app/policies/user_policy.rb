# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    platform_admin? || organization_admin?
  end

  def show?
    platform_admin? || same_organization? || record == user
  end

  def create?
    platform_admin? || (organization_admin? && same_organization?)
  end

  def update?
    platform_admin? || record == user || (organization_admin? && same_organization?)
  end

  def destroy?
    return false if record == user # Can't delete yourself
    platform_admin? || (organization_admin? && same_organization?)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if platform_admin?
        scope.all
      elsif user&.organization
        scope.where(organization: user.organization)
      else
        scope.where(id: user.id)
      end
    end
  end
end