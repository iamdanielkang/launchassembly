class ContactNotificationMailer < ApplicationMailer
  def new_contact_notification(contact)
    @contact = contact

    reply_to_email = contact.email.presence || ENV.fetch("RESEND_FROM_EMAIL", "simon@launchassembly.com.au")
    source_label = contact.try(:source) == "ai" ? "[AI] " : ""

    mail(
      to: ENV.fetch("NOTIFICATION_TO_EMAIL", "simon@launchassembly.com.au"),
      reply_to: reply_to_email,
      subject: "#{source_label}Project inquiry from #{contact.name}"
    )
  end
end
