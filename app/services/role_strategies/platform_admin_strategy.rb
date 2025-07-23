class RoleStrategies::PlatformAdminStrategy < RoleStrategies::BaseRoleStrategy
  PERMISSIONS = %w[
    manage_all_organizations
    manage_platform_users
    manage_platform_roles
    view_platform_analytics
    manage_system_settings
    access_platform_admin
  ].freeze

  def can_access?(controller, action)
    # Platform admins can access everything
    return true if has_permission?('manage_all_organizations')

    case controller.to_s
    when 'platform_admins/dashboard'
      has_permission?('access_platform_admin')
    when 'platform_admins/organizations'
      case action.to_s
      when 'index', 'show'
        has_permission?('manage_all_organizations')
      when 'new', 'create', 'edit', 'update', 'destroy'
        has_permission?('manage_all_organizations')
      else
        false
      end
    when 'platform_admins/users'
      has_permission?('manage_platform_users')
    when 'platform_admins/roles'
      has_permission?('manage_platform_roles')
    when 'platform_admins/analytics'
      has_permission?('view_platform_analytics')
    when 'platform_admins/settings'
      has_permission?('manage_system_settings')
    else
      false
    end
  end

  def available_permissions
    PERMISSIONS
  end

  def default_permissions
    %w[access_platform_admin]
  end

  def super_admin?
    has_permission?('manage_all_organizations')
  end
end