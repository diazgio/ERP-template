class RoleStrategyFactory
  STRATEGIES = {
    'platform_admin' => RoleStrategies::PlatformAdminStrategy,
    'organization_admin' => RoleStrategies::OrganizationAdminStrategy,
    'team_member' => RoleStrategies::TeamMemberStrategy
  }.freeze

  class << self
    def for_user(user, organization = nil)
      # Check platform admin roles first
      platform_role = user.roles.platform_roles.first
      if platform_role
        return STRATEGIES['platform_admin'].new(user, organization)
      end

      # Check organization admin roles
      org_role = organization ? 
        user.roles.organization_roles.where(organization: organization).first :
        user.roles.organization_roles.first

      if org_role
        return STRATEGIES['organization_admin'].new(user, organization || org_role.organization)
      end

      # Check team member roles
      team_role = organization ? 
        user.roles.team_member_roles.where(organization: organization).first :
        user.roles.team_member_roles.first

      if team_role
        return STRATEGIES['team_member'].new(user, organization || team_role.organization)
      end

      # Return a basic strategy for users without specific roles
      RoleStrategies::BaseRoleStrategy.new(user, organization)
    end

    def available_strategies
      STRATEGIES.keys
    end

    def permissions_for_strategy(strategy_type)
      strategy_class = STRATEGIES[strategy_type]
      return [] unless strategy_class

      strategy_class.const_get(:PERMISSIONS) rescue []
    end
  end
end