class RoleStrategies::BaseRoleStrategy
  def initialize(user, organization = nil)
    @user = user
    @organization = organization
  end

  def can_access?(controller, action)
    raise NotImplementedError, "Subclasses must implement can_access? method"
  end

  def available_permissions
    raise NotImplementedError, "Subclasses must implement available_permissions method"
  end

  def default_permissions
    []
  end

  protected

  attr_reader :user, :organization

  def has_permission?(permission)
    user.has_permission?(permission, organization)
  end

  def has_role?(role_name)
    user.has_role?(role_name, organization)
  end
end