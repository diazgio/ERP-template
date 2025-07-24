class Organizations::OrganizationAdmins::SettingsController < Organizations::OrganizationAdmins::BaseController
  def index
    @organization = current_organization
  end

  def update
    @organization = current_organization
    if @organization.update(organization_params)
      redirect_to organizations_organization_admins_settings_path, notice: 'Settings were successfully updated.'
    else
      render :index
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:name, :description, :domain, :industry, :time_zone, :status)
  end
end
