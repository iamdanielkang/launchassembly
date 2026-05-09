class Portal::BaseController < ApplicationController
  before_action :authenticate_portal!

  layout "portal"

  helper_method :current_company

  private

  def authenticate_portal!
    # Token in URL takes priority — store in session for subsequent requests
    if params[:token].present?
      company = Company.find_by(portal_token: params[:token], portal_enabled: true)
      if company
        session[:portal_company_id] = company.id
        # Redirect to strip token from URL (keeps it out of browser history / logs)
        redirect_to request.path and return
      end
    end

    unless current_company
      redirect_to root_path, alert: "Invalid or expired portal link."
    end
  end

  def current_company
    @current_company ||= Company.find_by(id: session[:portal_company_id], portal_enabled: true)
  end
end
