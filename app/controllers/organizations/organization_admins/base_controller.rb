class Organizations::OrganizationAdmins::BaseController < ApplicationController
  before_action :ensure_organization_admin
  before_action :set_current_organization
  layout 'organization'

  private

  def ensure_organization_admin
    unless Current.user&.organization_admin? || Current.user&.platform_admin?
      flash[:alert] = "Access denied. Organization admin privileges required."
      redirect_to root_path
    end
  end

  def set_current_organization
    # Set the current organization context
    if Current.user&.platform_admin? && params[:organization_id]
      Current.organization = Organization.find(params[:organization_id])
    elsif Current.organization.nil? # Only set if not already set
      Current.organization = Current.user&.organization
    end

    unless Current.organization
      flash[:alert] = "No organization context available."
      redirect_to root_path
    end
  end

  def current_user
    Current.user
  end

  def current_organization
    Current.organization
  end
end
