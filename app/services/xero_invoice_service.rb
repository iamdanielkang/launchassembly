class XeroInvoiceService
  class NotConnected < StandardError; end

  GST_TAX_TYPE = "OUTPUT".freeze # 10% GST on income (Australia)

  # Sales-revenue account code in the chart of accounts. Xero AU's default
  # template uses 200; override via env if your chart of accounts differs.
  SALES_ACCOUNT_CODE = ENV.fetch("XERO_SALES_ACCOUNT_CODE", "200").freeze

  # Sync the company's Xero Contact and return its xero_contact_id.
  #
  # The primary contact owns the top-level email (Xero treats this as the
  # main billing email); additional contacts populate ContactPersons with
  # IncludeInEmails: true, so Xero CCs them when emailing invoices.
  #
  # If the company already has a stored xero_contact_id, we update it in place
  # rather than creating a new one. This keeps Xero in sync as the recipient
  # list changes between invoices.
  def self.sync_company_contact!(opportunity, primary_contact:, additional_contacts: [])
    company = opportunity.company
    raise ArgumentError, "Opportunity has no company to invoice" if company.nil?
    raise ArgumentError, "An invoice needs a primary recipient" if primary_contact.nil?

    payload = build_company_payload(
      company,
      primary_contact:     primary_contact,
      additional_contacts: additional_contacts
    )

    if company.xero_contact_id.present?
      client.accounting_api.update_contact(tenant_id, company.xero_contact_id, contacts: [ payload ])
      return company.xero_contact_id
    end

    if primary_contact.email.present?
      response = client.accounting_api.get_contacts(tenant_id, where: { email_address: [ "==", primary_contact.email ] })
      if (hit = response.contacts&.first)
        client.accounting_api.update_contact(tenant_id, hit.contact_id, contacts: [ payload ])
        company.update!(xero_contact_id: hit.contact_id)
        return hit.contact_id
      end
    end

    response = client.accounting_api.create_contacts(tenant_id, contacts: [ payload ])
    xero_contact_id = response.contacts.first.contact_id

    company.update!(xero_contact_id: xero_contact_id)
    xero_contact_id
  end

  def self.create_invoice(opportunity:, primary_contact:, additional_contacts: [], description:, amount_cents:, due_in_days: 7, currency: "AUD")
    xero_contact_id = sync_company_contact!(
      opportunity,
      primary_contact:     primary_contact,
      additional_contacts: additional_contacts
    )
    amount_dollars = amount_cents / 100.0

    response = client.accounting_api.create_invoices(
      tenant_id,
      invoices: [
        {
          type:              "ACCREC",
          contact:           { contact_id: xero_contact_id },
          date:              Date.current.iso8601,
          due_date:          (Date.current + due_in_days.days).iso8601,
          status:            "DRAFT",
          line_amount_types: "Inclusive",
          currency_code:     currency,
          line_items: [
            {
              description:  description,
              quantity:     1,
              unit_amount:  amount_dollars,
              tax_type:     GST_TAX_TYPE,
              account_code: SALES_ACCOUNT_CODE
            }
          ]
        }
      ]
    )

    xero_invoice = response.invoices.first

    Invoice.create!(
      contact:             primary_contact,
      opportunity:         opportunity,
      description:         description,
      amount_cents:        amount_cents,
      currency:            currency,
      status:              "draft",
      xero_invoice_id:     xero_invoice.invoice_id,
      xero_invoice_number: xero_invoice.invoice_number
    )
  end

  # Authorises the draft invoice and asks Xero to email it to the primary +
  # CC'd contacts. Returns the updated Invoice.
  #
  # The email step is best-effort: if Xero refuses to send (Demo Company
  # restriction, transient outage, no email branding template, etc.) the
  # invoice still becomes AUTHORISED. A manual retry is exposed via
  # `email_invoice!`.
  def self.finalize_invoice(invoice)
    raise ArgumentError, "Invoice has no Xero ID" if invoice.xero_invoice_id.blank?

    # Resend line items alongside AUTHORISED so any draft created before
    # account_code was wired in still passes Xero's "account required" check.
    client.accounting_api.update_invoice(
      tenant_id,
      invoice.xero_invoice_id,
      invoices: [
        {
          status:     "AUTHORISED",
          line_items: [
            {
              description:  invoice.description,
              quantity:     1,
              unit_amount:  invoice.amount_dollars,
              tax_type:     GST_TAX_TYPE,
              account_code: SALES_ACCOUNT_CODE
            }
          ]
        }
      ]
    )

    online_url = fetch_online_invoice_url(invoice.xero_invoice_id)

    invoice.update!(
      status:                  "open",
      xero_online_invoice_url: online_url
    )
  end

  # Tells Xero to email the invoice. Returns true on success, false on failure
  # (failure is logged, never raised — invoice state isn't affected).
  def self.email_invoice!(invoice)
    return false if invoice.xero_invoice_id.blank?

    client.accounting_api.email_invoice(tenant_id, invoice.xero_invoice_id, {})
    true
  rescue StandardError => e
    Rails.logger.warn("[Xero] email_invoice failed for invoice #{invoice.id}: #{e.class}: #{e.message.to_s.truncate(300)}")
    false
  end

  def self.void_invoice(invoice)
    raise ArgumentError, "Invoice has no Xero ID" if invoice.xero_invoice_id.blank?

    client.accounting_api.update_invoice(
      tenant_id,
      invoice.xero_invoice_id,
      invoices: [ { status: "VOIDED" } ]
    )

    invoice.update!(status: "void")
  end

  def self.sync_from_xero(xero_invoice_id)
    invoice = Invoice.find_by(xero_invoice_id: xero_invoice_id)
    return nil if invoice.nil?

    response = client.accounting_api.get_invoice(tenant_id, xero_invoice_id)
    xero_invoice = response.invoices.first
    return nil if xero_invoice.nil?

    case xero_invoice.status
    when "PAID"
      invoice.update!(status: "paid", paid_at: Time.current) unless invoice.paid?
    when "VOIDED", "DELETED"
      invoice.update!(status: "void") unless invoice.void?
    when "AUTHORISED", "SUBMITTED"
      online_url = fetch_online_invoice_url(xero_invoice_id) if invoice.xero_online_invoice_url.blank?
      attrs = { status: "open" }
      attrs[:xero_online_invoice_url] = online_url if online_url
      invoice.update!(attrs) unless invoice.open?
    end

    invoice
  end

  def self.fetch_online_invoice_url(xero_invoice_id)
    response = client.accounting_api.get_online_invoice(tenant_id, xero_invoice_id)
    response.online_invoices.first&.online_invoice_url
  end

  def self.client
    connection = XeroConnection.current
    raise NotConnected, "Xero is not connected. Visit /super_admin/xero_connection/new." if connection.nil?
    connection.api_client
  end

  def self.tenant_id
    XeroConnection.current.tenant_id
  end

  def self.build_company_payload(company, primary_contact:, additional_contacts: [])
    primary_email = primary_contact&.email

    {
      name:           company.name,
      tax_number:     company.abn,
      email_address:  primary_email,
      first_name:     primary_contact&.name,
      phones:         primary_contact && primary_contact.phone.present? ? [ { phone_type: "MOBILE", phone_number: primary_contact.phone } ] : [],
      contact_persons: additional_contacts.compact.map do |c|
        {
          first_name:        c.name,
          email_address:     c.email,
          include_in_emails: true
        }
      end
    }
  end
end
