class SuperAdmin::BaseController < ApplicationController
  before_action :authenticate_user!
  before_action :require_super_admin!

  layout :resolve_layout

  private

  def require_super_admin!
    redirect_to root_path, alert: "Not authorized" unless current_user.super_admin?
  end

  def resolve_layout
    turbo_native_app? ? "super_admin_mobile" : "super_admin"
  end
end
