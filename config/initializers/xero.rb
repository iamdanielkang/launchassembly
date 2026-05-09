module Xero
  CLIENT_ID     = ENV["XERO_CLIENT_ID"]
  CLIENT_SECRET = ENV["XERO_CLIENT_SECRET"]
  REDIRECT_URI  = ENV["XERO_REDIRECT_URI"]
  WEBHOOK_KEY   = ENV["XERO_WEBHOOK_KEY"]

  SCOPES = %w[
    accounting.invoices
    accounting.contacts
    offline_access
  ].freeze

  def self.configured?
    CLIENT_ID.present? && CLIENT_SECRET.present? && REDIRECT_URI.present?
  end
end
