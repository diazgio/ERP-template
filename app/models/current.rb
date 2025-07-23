class Current < ActiveSupport::CurrentAttributes
  attribute :session, :organization
  delegate :user, to: :session, allow_nil: true

  def role_strategy
    @role_strategy ||= RoleStrategyFactory.for_user(user, organization) if user
  end

  def can_access?(controller, action)
    role_strategy&.can_access?(controller, action) || false
  end

  def platform_admin?
    user&.platform_admin? || false
  end

  def organization_admin?
    user&.organization_admin? || false
  end
end
