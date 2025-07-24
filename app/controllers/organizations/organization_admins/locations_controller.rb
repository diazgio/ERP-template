class Organizations::OrganizationAdmins::LocationsController < Organizations::OrganizationAdmins::BaseController
  def index
    @organization = current_organization
    @locations = @organization.locations.includes(:users).order(:name)
    @total_locations = @locations.count
    @active_locations = @locations.where(status: 'active').count
    @total_users_across_locations = @organization.users.joins(:user_locations).distinct.count
  end

  def show
    @location = current_organization.locations.find(params[:id])
    @location_users = @location.users.includes(:roles)
    @team_members = @location.team_members
    @location_admins = @location.location_admins
    @recent_assignments = @location.user_locations.includes(:user).order(assigned_at: :desc).limit(5)
  end

  def new
    @location = current_organization.locations.build
  end

  def create
    @location = current_organization.locations.build(location_params)
    
    if @location.save
      redirect_to organizations_organization_admins_location_path(@location), 
                  notice: 'Location was successfully created.'
    else
      render :new
    end
  end

  def edit
    @location = current_organization.locations.find(params[:id])
  end

  def update
    @location = current_organization.locations.find(params[:id])
    
    if @location.update(location_params)
      redirect_to organizations_organization_admins_location_path(@location), 
                  notice: 'Location was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @location = current_organization.locations.find(params[:id])
    
    if @location.users.any?
      redirect_to organizations_organization_admins_locations_path, 
                  alert: 'Cannot delete location with assigned users. Please reassign users first.'
    else
      @location.destroy
      redirect_to organizations_organization_admins_locations_path, 
                  notice: 'Location was successfully deleted.'
    end
  end

  private

  def location_params
    params.require(:location).permit(:name, :address, :city, :state, :zip_code, 
                                   :phone, :email, :status, :description)
  end
end
