class PortalMailer < ApplicationMailer
  def welcome(company, recipient_email:)
    @company    = company
    @portal_url = portal_root_url(token: company.portal_token)
    mail(to: recipient_email, subject: "Your Launch Assembly Client Portal")
  end
end
