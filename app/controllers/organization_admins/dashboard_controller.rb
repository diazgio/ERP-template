class OrganizationAdmins::DashboardController < OrganizationAdmins::BaseController
  def index
    @organization = current_organization
    @users_count = current_organization.users.count
    @roles_count = current_organization.roles.count
    @recent_users = current_organization.users.order(created_at: :desc).limit(5)
  end
end