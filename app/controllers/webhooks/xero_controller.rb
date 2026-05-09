class Webhooks::XeroController < ApplicationController
  skip_before_action :verify_authenticity_token
  skip_before_action :allow_browser, raise: false

  def create
    raw_body  = request.raw_post
    signature = request.headers["x-xero-signature"].to_s

    unless valid_signature?(raw_body, signature)
      Rails.logger.warn("[XeroWebhook] signature mismatch")
      head :unauthorized
      return
    end

    payload = JSON.parse(raw_body) rescue {}
    Array(payload["events"]).each do |event|
      process_event(event)
    end

    head :ok
  rescue StandardError => e
    Rails.logger.error("[XeroWebhook] #{e.class}: #{e.message}")
    head :ok
  end

  private

  def valid_signature?(raw_body, signature)
    return false if Xero::WEBHOOK_KEY.blank? || signature.blank?

    digest = OpenSSL::HMAC.digest("sha256", Xero::WEBHOOK_KEY, raw_body)
    computed = Base64.strict_encode64(digest)

    ActiveSupport::SecurityUtils.secure_compare(computed, signature)
  end

  def process_event(event)
    return unless event["eventCategory"] == "INVOICE"
    return unless event["eventType"] == "UPDATE"

    xero_invoice_id = event["resourceId"]
    return if xero_invoice_id.blank?

    XeroInvoiceService.sync_from_xero(xero_invoice_id)
  end
end
