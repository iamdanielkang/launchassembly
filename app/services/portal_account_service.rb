class PortalAccountService
  def self.create_for_company!(company)
    token = SecureRandom.urlsafe_base64(32)

    company.update!(
      portal_token:   token,
      portal_enabled: true
    )

    token
  end
end
