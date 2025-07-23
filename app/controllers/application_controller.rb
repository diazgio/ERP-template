class ApplicationController < ActionController::Base
  include Authentication
  include Pundit
  
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Pundit: allow `user` instead of `current_user`
  def pundit_user
    Current.user
  end

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back_or_to root_path
  end

  def redirect_back_or_to(fallback_location)
    redirect_to(request.referer || fallback_location)
  end
end
