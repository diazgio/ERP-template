class PlatformAdmins::DashboardController < PlatformAdmins::BaseController
  def index
    @organizations_count = Organization.count
    @users_count = User.count
    @active_organizations = Organization.active.count
    @recent_organizations = Organization.order(created_at: :desc).limit(5)
  end
end