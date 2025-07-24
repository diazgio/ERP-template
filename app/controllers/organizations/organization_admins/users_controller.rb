class Organizations::OrganizationAdmins::UsersController < Organizations::OrganizationAdmins::BaseController
  def index
    @organization = current_organization
    @users = @organization.users.order(created_at: :desc)
    @roles = @organization.roles
  end

  def show
    @user = current_organization.users.find(params[:id])
  end

  def new
    @user = current_organization.users.build
  end

  def create
    @user = current_organization.users.build(user_params)
    if @user.save
      redirect_to organizations_organization_admins_user_path(@user), notice: 'User was successfully created.'
    else
      render :new
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :role_ids)
  end
end
