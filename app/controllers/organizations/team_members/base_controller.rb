class Organizations::TeamMembers::BaseController < ApplicationController
  before_action :require_authentication
  before_action :require_team_member_access
  before_action :set_current_organization
  layout 'team_member'

  private

  def require_team_member_access
    unless Current.user&.roles&.any?(&:team_member?)
      redirect_to root_path, alert: "Access denied. Team member access required."
    end
  end

  def set_current_organization
    Current.organization = Current.user&.organization
  end

  def current_organization
    Current.organization
  end
end
