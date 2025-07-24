class HomeController < ApplicationController
  allow_unauthenticated_access only: :index

  def index
    if Current.user
      redirect_based_on_role
    # else
      # redirect_to new_session_path
    end
  end

  private

  def redirect_based_on_role
    if Current.user.platform_admin?
      redirect_to platform_admins_root_path
    elsif Current.user.organization_admin? || Current.user.organization
      # Set the current organization context for organization admins
      Current.organization = Current.user.organization if Current.user.organization
      redirect_to organization_admins_root_path
    else
      # User without organization - show welcome page
      render :welcome
    end
  end
end