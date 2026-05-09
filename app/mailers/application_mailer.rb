class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("RESEND_FROM_EMAIL", "simon@launchassembly.com.au"),
          reply_to: ENV.fetch("RESEND_REPLY_TO", "simon@launchassembly.com.au")
  layout "mailer"
end
