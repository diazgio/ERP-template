class RoleStrategies::TeamMemberStrategy < RoleStrategies::BaseRoleStrategy
  PERMISSIONS = %w[
    view_own_profile
    edit_own_profile
    view_team_members
    view_location_info
    submit_reports
    view_assigned_tasks
    mark_tasks_complete
    request_time_off
    view_schedules
  ].freeze

  def can_access?(controller, action)
    # Basic access for team members
    case controller.to_s
    when 'profiles'
      case action.to_s
      when 'show', 'edit', 'update'
        has_permission?('view_own_profile') || has_permission?('edit_own_profile')
      else
        false
      end
    when 'team_members'
      case action.to_s
      when 'index', 'show'
        has_permission?('view_team_members')
      else
        false
      end
    when 'locations'
      case action.to_s
      when 'show'
        has_permission?('view_location_info')
      else
        false
      end
    when 'reports'
      case action.to_s
      when 'new', 'create'
        has_permission?('submit_reports')
      when 'index', 'show'
        has_permission?('submit_reports')
      else
        false
      end
    when 'tasks'
      case action.to_s
      when 'index', 'show'
        has_permission?('view_assigned_tasks')
      when 'update'
        has_permission?('mark_tasks_complete')
      else
        false
      end
    when 'schedules'
      has_permission?('view_schedules')
    when 'time_off_requests'
      has_permission?('request_time_off')
    else
      false
    end
  end

  def available_permissions
    PERMISSIONS
  end

  def default_permissions
    %w[
      view_own_profile
      edit_own_profile
      view_team_members
      view_location_info
      view_schedules
    ]
  end
end
