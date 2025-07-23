class PlatformAdmins::BaseController < ApplicationController
  before_action :ensure_platform_admin
  layout 'platform_admin'

  private

  def ensure_platform_admin
    unless Current.user&.platform_admin?
      flash[:alert] = "Access denied. Platform admin privileges required."
      redirect_to root_path
    end
  end

  def current_user
    Current.user
  end
end