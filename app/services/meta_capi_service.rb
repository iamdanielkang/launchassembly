# frozen_string_literal: true

require "digest"
require "httparty"

# Service for sending events to Meta's Conversions API (CAPI)
# This enables server-side event tracking for better attribution and measurement
class MetaCapiService
  include HTTParty
  base_uri "https://graph.facebook.com/v21.0"

  PIXEL_ID = ENV["META_PIXEL_ID"]

  class << self
    # Send a CompleteRegistration event when a contact is created
    #
    # @param contact [Contact] The contact record
    # @param event_id [String] Unique event ID for deduplication with browser event
    # @param fbp [String, nil] The _fbp cookie value from the browser
    # @param fbc [String, nil] The _fbc cookie value from the browser (click ID)
    # @param user_agent [String, nil] The client's user agent string
    # @param client_ip [String, nil] The client's IP address
    # @param event_source_url [String] The URL where the event occurred
    def send_complete_registration(contact:, event_id:, fbp: nil, fbc: nil, user_agent: nil, client_ip: nil, event_source_url:)
      return unless access_token.present?

      event_data = build_complete_registration_event(
        contact: contact,
        event_id: event_id,
        fbp: fbp,
        fbc: fbc,
        user_agent: user_agent,
        client_ip: client_ip,
        event_source_url: event_source_url
      )

      send_event(event_data)
    end

    private

    def access_token
      ENV["META_CAPI_ACCESS_TOKEN"]
    end

    def build_complete_registration_event(contact:, event_id:, fbp:, fbc:, user_agent:, client_ip:, event_source_url:)
      user_data = build_user_data(
        contact: contact,
        fbp: fbp,
        fbc: fbc,
        user_agent: user_agent,
        client_ip: client_ip
      )

      {
        event_name: "CompleteRegistration",
        event_time: Time.current.to_i,
        event_id: event_id,
        event_source_url: event_source_url,
        action_source: "website",
        user_data: user_data,
        custom_data: {
          lead_id: contact.id,
          content_name: "Lead Form Submission",
          content_category: contact.try(:source) || "home"
        }
      }
    end

    def build_user_data(contact:, fbp:, fbc:, user_agent:, client_ip:)
      data = {
        # External ID - the lead's database ID (hashed)
        external_id: hash_value(contact.id.to_s),
        # Email - must be hashed
        em: hash_value(normalize_email(contact.email)),
      }

      # Phone - must be hashed, normalize to digits only with country code
      if contact.phone.present?
        data[:ph] = hash_value(normalize_phone(contact.phone))
      end

      # First name - extract from full name and hash
      if contact.name.present?
        first_name = contact.name.split.first
        data[:fn] = hash_value(first_name.downcase.strip) if first_name.present?

        # Last name - extract from full name and hash
        last_name = contact.name.split[1..-1]&.join(" ")
        data[:ln] = hash_value(last_name.downcase.strip) if last_name.present?
      end

      # Browser ID from _fbp cookie - do NOT hash
      data[:fbp] = fbp if fbp.present?

      # Click ID from _fbc cookie - do NOT hash
      data[:fbc] = fbc if fbc.present?

      # Client IP address - do NOT hash
      data[:client_ip_address] = client_ip if client_ip.present?

      # Client User Agent - do NOT hash
      data[:client_user_agent] = user_agent if user_agent.present?

      data
    end

    # SHA256 hash as required by Meta
    def hash_value(value)
      return nil if value.blank?
      Digest::SHA256.hexdigest(value.to_s.downcase.strip)
    end

    # Normalize email: lowercase, trim whitespace
    def normalize_email(email)
      email.to_s.downcase.strip
    end

    # Normalize phone: remove all non-digits, ensure country code
    def normalize_phone(phone)
      # Remove all non-digit characters
      digits = phone.to_s.gsub(/\D/, "")

      # If starts with 0 (Australian format), replace with 61
      if digits.start_with?("0")
        digits = "61" + digits[1..-1]
      end

      # If doesn't start with country code, assume Australian
      unless digits.start_with?("61") || digits.length > 10
        digits = "61" + digits
      end

      digits
    end

    def send_event(event_data)
      payload = {
        data: [ event_data ].to_json,
        access_token: access_token
      }

      response = post("/#{PIXEL_ID}/events", body: payload)

      if response.success?
        Rails.logger.info("[MetaCapiService] Event sent successfully: #{event_data[:event_name]} (event_id: #{event_data[:event_id]})")
        response
      else
        Rails.logger.error("[MetaCapiService] Failed to send event: #{response.body}")
        response
      end
    rescue StandardError => e
      Rails.logger.error("[MetaCapiService] Error sending event: #{e.message}")
      nil
    end
  end
end

