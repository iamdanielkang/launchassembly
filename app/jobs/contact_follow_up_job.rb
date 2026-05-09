class ContactFollowUpJob < ApplicationJob
  def perform(contact)
    return if contact.claimed?

    ContactFollowUpMailer.booking_link(contact).deliver_now if contact.email.present?
    TwilioService.send_contact_follow_up(contact) if contact.phone.present?
  end
end
