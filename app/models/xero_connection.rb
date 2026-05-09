class XeroConnection < ApplicationRecord
  encrypts :access_token, :refresh_token

  REFRESH_LEEWAY = 5.minutes

  def self.current
    order(updated_at: :desc).first
  end

  def self.connected?
    current.present?
  end

  def expired?
    expires_at.blank? || expires_at <= Time.current
  end

  def expiring_soon?
    expires_at.present? && expires_at <= REFRESH_LEEWAY.from_now
  end

  # Returns a configured xero-ruby ApiClient with a valid (refreshed if needed)
  # access token. Persists any refreshed token-set back to this row.
  def api_client
    refresh! if expiring_soon?

    client = build_api_client
    client.set_token_set(token_set)
    client
  end

  # Apply a fresh OAuth token-set returned by xero-ruby (after exchange or refresh)
  # to this row.
  def apply_token_set!(token_set)
    update!(
      access_token:  token_set["access_token"],
      refresh_token: token_set["refresh_token"],
      expires_at:    Time.at(token_set["expires_at"].to_i)
    )
  end

  private

  def token_set
    {
      "access_token"  => access_token,
      "refresh_token" => refresh_token,
      "expires_at"    => expires_at&.to_i
    }
  end

  def refresh!
    client = build_api_client
    client.set_token_set(token_set)
    new_token_set = client.refresh_token_set(token_set)
    apply_token_set!(new_token_set)
  end

  def build_api_client
    XeroRuby::ApiClient.new(credentials: {
      client_id:     Xero::CLIENT_ID,
      client_secret: Xero::CLIENT_SECRET,
      redirect_uri:  Xero::REDIRECT_URI,
      scopes:        Xero::SCOPES.join(" ")
    })
  end
end
