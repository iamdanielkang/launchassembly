class ApplicationController < ActionController::Base
  include DeviceFormat
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # Skip browser check for Hotwire Native apps (WKWebView/Android WebView are modern but may not pass the check)
  allow_browser versions: :modern, unless: -> { turbo_native_app? }

  layout :resolve_application_layout

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def after_sign_in_path_for(resource)
    if resource.client? && resource.lead
      session[:portal_lead_id] = resource.lead.id
      portal_root_path
    else
      super_admin_root_path
    end
  end

  def after_sign_out_path_for(_resource_or_scope)
    turbo_native_app? ? new_user_session_path : root_path
  end

  def resolve_application_layout
    if turbo_native_app? && devise_controller?
      "native_auth"
    else
      "application"
    end
  end
end
