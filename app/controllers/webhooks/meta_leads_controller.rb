class Webhooks::MetaLeadsController < ApplicationController
  # Skip CSRF for webhook callbacks
  skip_before_action :verify_authenticity_token

  # GET /webhooks/meta/leads
  # Meta uses this to verify the webhook endpoint
  def verify
    mode = params["hub.mode"]
    token = params["hub.verify_token"]
    challenge = params["hub.challenge"]

    if mode == "subscribe" && token == verify_token
      Rails.logger.info("[MetaLeadsWebhook] Webhook verified successfully")
      render plain: challenge, status: :ok
    else
      Rails.logger.warn("[MetaLeadsWebhook] Webhook verification failed - token mismatch")
      head :forbidden
    end
  end

  # POST /webhooks/meta/leads
  # Meta sends lead data here when a user submits an instant form
  def create
    Rails.logger.info("[MetaLeadsWebhook] Received webhook: #{request.body.read}")
    request.body.rewind

    payload = JSON.parse(request.body.read)

    # Log the full payload for debugging (remove in production once stable)
    Rails.logger.info("[MetaLeadsWebhook] Payload: #{payload.inspect}")

    # Process each entry in the webhook
    payload["entry"]&.each do |entry|
      process_entry(entry)
    end

    head :ok
  rescue JSON::ParserError => e
    Rails.logger.error("[MetaLeadsWebhook] JSON parse error: #{e.message}")
    head :bad_request
  rescue StandardError => e
    Rails.logger.error("[MetaLeadsWebhook] Error processing webhook: #{e.message}")
    Rails.logger.error(e.backtrace.first(10).join("\n"))
    head :ok # Return 200 to prevent Meta from retrying
  end

  private

  def verify_token
    # TODO: Set this in your credentials or environment variables
    # Rails.application.credentials.dig(:meta, :webhook_verify_token)
    ENV.fetch("META_WEBHOOK_VERIFY_TOKEN", Rails.application.credentials.dig(:meta, :webhook_verify_token))
  end

  def process_entry(entry)
    # Each entry can have multiple changes
    entry["changes"]&.each do |change|
      next unless change["field"] == "leadgen"

      leadgen_data = change["value"]
      process_lead(leadgen_data)
    end
  end

  def process_lead(leadgen_data)
    # TODO: The actual field names will depend on your instant form configuration
    # This is a placeholder structure - update once you have the actual payload format

    Rails.logger.info("[MetaLeadsWebhook] Processing lead: #{leadgen_data.inspect}")

    # Extract lead data from the webhook payload
    # Meta sends a leadgen_id that you can use to fetch full lead details via Graph API
    # Or the data may be included directly depending on your setup

    lead_id = leadgen_data["leadgen_id"]
    form_id = leadgen_data["form_id"]
    page_id = leadgen_data["page_id"]
    created_time = leadgen_data["created_time"]

    Rails.logger.info("[MetaLeadsWebhook] Lead ID: #{lead_id}, Form ID: #{form_id}, Page ID: #{page_id}")

    # PLACEHOLDER: Process the lead data
    # Once you know the exact payload structure, you can:
    # 1. Create a Lead record
    # 2. Send notifications
    # 3. Fetch additional data from Graph API if needed

    # Example of what creating a lead might look like:
    # lead = Lead.create!(
    #   name: extract_field(leadgen_data, "full_name"),
    #   email: extract_field(leadgen_data, "email"),
    #   phone: extract_field(leadgen_data, "phone_number"),
    #   project_description: extract_field(leadgen_data, "project_description") || "Meta Lead Ad submission",
    #   source: "meta_lead_ad",
    #   meta_lead_id: lead_id,
    #   meta_form_id: form_id
    # )
    #
    # send_notifications(lead)
  end

  def extract_field(leadgen_data, field_name)
    # Meta may send field_data as an array of {name, values} hashes
    # This is a placeholder - adjust based on actual payload structure
    field_data = leadgen_data["field_data"]
    return nil unless field_data.is_a?(Array)

    field = field_data.find { |f| f["name"] == field_name }
    field&.dig("values")&.first
  end

  def send_notifications(contact)
    # Send email notification
    begin
      ContactNotificationMailer.new_contact_notification(contact).deliver_now
      Rails.logger.info("[MetaLeadsWebhook] Email notification sent for contact ##{contact.id}")
    rescue StandardError => e
      Rails.logger.error("[MetaLeadsWebhook] Email notification error: #{e.message}")
    end

    # Send SMS notification
    begin
      TwilioService.send_contact_notification(contact)
    rescue StandardError => e
      Rails.logger.error("[MetaLeadsWebhook] SMS notification error: #{e.message}")
    end
  end
end
