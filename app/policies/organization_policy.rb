# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def index?
    platform_admin?
  end

  def show?
    platform_admin? || same_organization?
  end

  def create?
    platform_admin?
  end

  def update?
    platform_admin? || (same_organization? && organization_admin?)
  end

  def destroy?
    platform_admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if platform_admin?
        scope.all
      elsif user&.organization
        scope.where(id: user.organization.id)
      else
        scope.none
      end
    end
  end
end