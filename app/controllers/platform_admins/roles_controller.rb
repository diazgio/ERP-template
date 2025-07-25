class PlatformAdmins::RolesController < PlatformAdmins::BaseController
  before_action :set_role, only: [:show, :edit, :update, :destroy]

  def index
    @roles = policy_scope(Role).includes(:organization, :user_roles, :users).order(:organization_id, :role_type, :name)
    @role_types = Role::ROLE_TYPES.map(&:humanize)
    @organizations = Organization.all.order(:name)
  end

  def show
    authorize @role
  end

  def new
    @role = Role.new
    authorize @role
    @organizations = Organization.all.order(:name)
  end

  def create
    @role = Role.new(role_params)
    authorize @role

    if @role.save
      redirect_to platform_admins_role_path(@role), 
                  notice: 'Role was successfully created.'
    else
      @organizations = Organization.all.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @role
    @organizations = Organization.all.order(:name)
  end

  def update
    authorize @role

    if @role.update(role_params)
      redirect_to platform_admins_role_path(@role), 
                  notice: 'Role was successfully updated.'
    else
      @organizations = Organization.all.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @role
    
    if @role.user_roles.any?
      redirect_to platform_admins_roles_path, 
                  alert: 'Cannot delete role that is assigned to users. Remove all user assignments first.'
    else
      @role.destroy
      redirect_to platform_admins_roles_path, 
                  notice: 'Role was successfully deleted.'
    end
  end

  private

  def set_role
    @role = Role.find(params[:id])
  end

  def role_params
    params.require(:role).permit(:name, :role_type, :description, :organization_id, :is_active)
  end
end
