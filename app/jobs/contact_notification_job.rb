class ContactNotificationJob < ApplicationJob
  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(contact)
    ContactNotificationMailer.new_contact_notification(contact).deliver_now
    TwilioService.send_contact_notification(contact)
  end
end
