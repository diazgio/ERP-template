class Organizations::OrganizationAdmins::UsersController < Organizations::OrganizationAdmins::BaseController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  
  def index
    @organization = current_organization
    @users = @organization.users.includes(:user_roles, :roles, :user_locations, :locations).order(created_at: :desc)
    @roles = @organization.roles
  end

  def show
    # @user is set by before_action
  end

  def new
    @user = current_organization.users.build
    @roles = current_organization.roles
    @locations = current_organization.locations
  end

  def create
    @user = current_organization.users.build(user_params)
    if @user.save
      assign_roles_and_locations
      redirect_to organizations_organization_admins_user_path(@user), notice: 'User was successfully created.'
    else
      @roles = current_organization.roles
      @locations = current_organization.locations
      render :new
    end
  end

  def edit
    @roles = current_organization.roles
    @locations = current_organization.locations
  end

  def update
    if @user.update(user_params)
      assign_roles_and_locations
      redirect_to organizations_organization_admins_user_path(@user), notice: 'User was successfully updated.'
    else
      @roles = current_organization.roles
      @locations = current_organization.locations
      render :edit
    end
  end

  def destroy
    @user.destroy
    redirect_to organizations_organization_admins_users_path, notice: 'User was successfully deleted.'
  end

  private

  def set_user
    @user = current_organization.users.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email_address, :password, :password_confirmation, 
                                 role_ids: [], location_ids: [], user_locations_attributes: [:location_id, :role])
  end

  def assign_roles_and_locations
    # Handle role assignments
    if params[:user][:role_ids].present?
      @user.user_roles.destroy_all
      params[:user][:role_ids].reject(&:blank?).each do |role_id|
        @user.user_roles.create(role_id: role_id)
      end
    end

    # Handle location assignments
    if params[:user][:location_assignments].present?
      @user.user_locations.destroy_all
      params[:user][:location_assignments].each do |location_id, assignment_data|
        next if assignment_data[:assigned].blank?
        
        @user.user_locations.create(
          location_id: location_id,
          role: assignment_data[:role] || 'team_member',
          assigned_at: Time.current
        )
      end
    end
  end
end
