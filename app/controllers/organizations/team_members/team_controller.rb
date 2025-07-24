class Organizations::TeamMembers::TeamController < Organizations::TeamMembers::BaseController
  def index
    @location = Current.user.primary_location
    @team_members = @location.team_members if @location
    @location_admins = @location.location_admins if @location
  end

  def show
    @location = Current.user.primary_location
    @team_member = @location.users.find(params[:id]) if @location
  end
end
