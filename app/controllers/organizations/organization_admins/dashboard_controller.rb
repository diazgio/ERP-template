class Organizations::OrganizationAdmins::DashboardController < Organizations::OrganizationAdmins::BaseController
  def index
    @organization = current_organization
    @current_user = Current.user
    
    # Organization admin sees everything
    @users_count = current_organization.users.count
    @roles_count = current_organization.roles.count
    @recent_users = current_organization.users.order(created_at: :desc).limit(5)
    @locations = current_organization.locations.includes(:users)
    @locations_count = @locations.count
  end
end
