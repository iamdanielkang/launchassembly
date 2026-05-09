class ContactMetaCapiJob < ApplicationJob
  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(contact, event_id:, fbp: nil, fbc: nil, user_agent: nil, client_ip: nil, event_source_url:)
    MetaCapiService.send_complete_registration(
      contact: contact,
      event_id: event_id,
      fbp: fbp,
      fbc: fbc,
      user_agent: user_agent,
      client_ip: client_ip,
      event_source_url: event_source_url
    )
  end
end
