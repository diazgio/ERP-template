class Organizations::TeamMembers::DashboardController < Organizations::TeamMembers::BaseController
  def index
    @organization = current_organization
    @current_user = Current.user
    @user_location = @current_user.primary_location
    
    if @user_location
      @location_users_count = @user_location.users.count
      @location_team_members = @user_location.team_members.limit(5)
      @location_admins = @user_location.location_admins
    end
  end
end
