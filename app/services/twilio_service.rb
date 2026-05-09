class TwilioService
  class << self
    include Rails.application.routes.url_helpers

    def send_contact_notification(contact)
      return unless admin_configured?

      message_body = build_contact_message(contact)

      client.messages.create(
        from: from_number,
        to: to_number,
        body: message_body
      )

      Rails.logger.info("[TwilioService] SMS notification sent for contact ##{contact.id}")
    rescue Twilio::REST::RestError => e
      Rails.logger.error("[TwilioService] Failed to send SMS: #{e.message}")
      raise
    end

    def send_contact_follow_up(contact)
      return unless outbound_configured?
      return if contact.phone.blank?

      booking_url = ENV.fetch("BOOKING_URL", "https://savvycal.com/launchassembly/discovery")
      first_name  = contact.name.to_s.split.first
      greeting    = first_name.present? ? "Hey #{first_name}" : "Hey"

      body = "#{greeting}, Simon from Launch Assembly here, thanks for getting in touch. " \
             "Would love to chat about your software project, if it's easiest, you can grab a time whenever works here: #{booking_url}"

      client.messages.create(from: from_number, to: contact.phone, body: body)

      Rails.logger.info("[TwilioService] Follow-up SMS sent for contact ##{contact.id}")
    rescue Twilio::REST::RestError => e
      Rails.logger.error("[TwilioService] Failed to send follow-up SMS: #{e.message}")
      raise
    end

    private

    def outbound_configured?
      account_sid.present? && auth_token.present? && from_number.present?
    end

    def admin_configured?
      outbound_configured? && to_number.present?
    end

    def client
      @client ||= Twilio::REST::Client.new(account_sid, auth_token)
    end

    def account_sid
      ENV["TWILIO_ACCOUNT_SID"]
    end

    def auth_token
      ENV["TWILIO_AUTH_TOKEN"]
    end

    def from_number
      ENV["TWILIO_MASTER_PHONE_NUMBER"]
    end

    def to_number
      ENV["NOTIFICATION_TO_PHONE_NUMBER"]
    end

    def build_contact_message(contact)
      source_emoji = contact.try(:source) == "ai" ? "🤖" : "🚀"
      message = "#{source_emoji} New Lead"
      message += " (AI Page)" if contact.try(:source) == "ai"
      message += "!\n"
      message += "Name: #{contact.name}\n"
      message += "Email: #{contact.email}\n"
      message += "Phone: #{contact.phone}\n" if contact.phone.present?
      message += "Project: #{contact.project_description.truncate(100)}\n\n"
      message += "I've got this: #{claim_contact_url(claim_token: contact.claim_token)}"
      message
    end
  end
end
