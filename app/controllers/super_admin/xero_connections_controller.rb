class SuperAdmin::XeroConnectionsController < SuperAdmin::BaseController
  def new
    unless Xero.configured?
      redirect_to super_admin_root_path, alert: "Xero credentials not configured. Set XERO_CLIENT_ID, XERO_CLIENT_SECRET, and XERO_REDIRECT_URI."
      return
    end

    redirect_to api_client.authorization_url, allow_other_host: true
  end

  def callback
    if params[:error].present?
      redirect_to super_admin_root_path, alert: "Xero authorization failed: #{params[:error]}"
      return
    end

    client = api_client
    token_set = client.get_token_set_from_callback(params)

    # Pick the first connected tenant (Simon connects a single org).
    client.set_token_set(token_set)
    connections = client.connections
    tenant = connections.first
    if tenant.nil?
      redirect_to super_admin_root_path, alert: "Connected to Xero but no organisations are linked."
      return
    end

    XeroConnection.delete_all
    connection = XeroConnection.create!(
      access_token:  token_set["access_token"],
      refresh_token: token_set["refresh_token"],
      expires_at:    Time.at(token_set["expires_at"].to_i),
      tenant_id:     tenant["tenantId"],
      tenant_name:   tenant["tenantName"]
    )

    redirect_to super_admin_root_path, notice: "Connected to Xero (#{connection.tenant_name})."
  rescue StandardError => e
    Rails.logger.error("[XeroConnections#callback] #{e.class}: #{e.message}")
    redirect_to super_admin_root_path, alert: "Xero connection error: #{e.message}"
  end

  def destroy
    XeroConnection.delete_all
    redirect_to super_admin_root_path, notice: "Disconnected from Xero."
  end

  private

  def api_client
    XeroRuby::ApiClient.new(credentials: {
      client_id:     Xero::CLIENT_ID,
      client_secret: Xero::CLIENT_SECRET,
      redirect_uri:  Xero::REDIRECT_URI,
      scopes:        Xero::SCOPES.join(" ")
    })
  end
end
