class ContactFollowUpMailer < ApplicationMailer
  def booking_link(contact)
    @contact = contact
    @first_name = contact.name.to_s.split.first
    @booking_url = ENV.fetch("BOOKING_URL", "https://savvycal.com/launchassembly/discovery")

    mail(
      to: contact.email,
      subject: "Quick chat about your project?"
    )
  end
end
