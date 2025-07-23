class RoleStrategies::OrganizationAdminStrategy < RoleStrategies::BaseRoleStrategy
  PERMISSIONS = %w[
    manage_organization_users
    manage_organization_roles
    manage_organization_settings
    view_organization_analytics
    manage_organization_data
    access_organization_admin
    manage_departments
    manage_projects
    manage_finances
    manage_inventory
    manage_reports
  ].freeze

  def can_access?(controller, action)
    # Check if user belongs to the organization
    return false unless user.organization == organization

    case controller.to_s
    when 'organization_admins/dashboard'
      has_permission?('access_organization_admin')
    when 'organization_admins/users'
      case action.to_s
      when 'index', 'show'
        has_permission?('manage_organization_users')
      when 'new', 'create', 'edit', 'update', 'destroy'
        has_permission?('manage_organization_users')
      else
        false
      end
    when 'organization_admins/roles'
      has_permission?('manage_organization_roles')
    when 'organization_admins/settings'
      has_permission?('manage_organization_settings')
    when 'organization_admins/analytics'
      has_permission?('view_organization_analytics')
    when 'organization_admins/departments'
      has_permission?('manage_departments')
    when 'organization_admins/projects'
      has_permission?('manage_projects')
    when 'organization_admins/finances'
      has_permission?('manage_finances')
    when 'organization_admins/inventory'
      has_permission?('manage_inventory')
    when 'organization_admins/reports'
      has_permission?('manage_reports')
    else
      false
    end
  end

  def available_permissions
    PERMISSIONS
  end

  def default_permissions
    %w[access_organization_admin view_organization_analytics]
  end

  def organization_owner?
    has_permission?('manage_organization_settings')
  end
end