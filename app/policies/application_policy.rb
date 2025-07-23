# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  protected

  def current_organization
    Current.organization
  end

  def role_strategy
    Current.role_strategy
  end

  def platform_admin?
    user&.platform_admin?
  end

  def organization_admin?
    user&.organization_admin?
  end

  def same_organization?
    return false unless record.respond_to?(:organization)
    record.organization == current_organization
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      raise NoMethodError, "You must define #resolve in #{self.class}"
    end

    protected

    def platform_admin?
      user&.platform_admin?
    end

    def current_organization
      Current.organization
    end

    private

    attr_reader :user, :scope
  end
end
