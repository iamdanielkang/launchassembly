class SuperAdmin::InvoicesController < SuperAdmin::BaseController
  before_action :set_opportunity
  before_action :set_invoice, only: [ :show, :finalize_invoice, :void_invoice, :destroy, :resend_email ]

  def new
    @invoice = Invoice.new
  end

  def create
    primary, additional = resolve_recipients!
    XeroInvoiceService.create_invoice(
      opportunity:         @opportunity,
      primary_contact:     primary,
      additional_contacts: additional,
      description:         params[:invoice][:description],
      amount_cents:        (params[:invoice][:amount].to_f * 100).to_i,
      due_in_days:         params[:invoice][:due_in_days].presence&.to_i || 7
    )

    redirect_to super_admin_opportunity_path(@opportunity), notice: "Invoice created as draft."
  rescue XeroInvoiceService::NotConnected => e
    redirect_to super_admin_opportunity_path(@opportunity), alert: e.message
  rescue ArgumentError => e
    flash.now[:alert] = e.message
    @invoice = Invoice.new
    render :new, status: :unprocessable_entity
  rescue StandardError => e
    flash.now[:alert] = "Xero error: #{user_facing_xero_error(e)}"
    @invoice = Invoice.new
    render :new, status: :unprocessable_entity
  end

  def show
  end

  def finalize_invoice
    emailed = XeroInvoiceService.finalize_invoice(@invoice)
    notice = if emailed
               "Invoice finalised — Xero is emailing the recipients."
             else
               "Invoice finalised. Email send failed — try Resend Email, or send manually from Xero."
             end
    redirect_to super_admin_opportunity_path(@opportunity), notice: notice
  rescue StandardError => e
    redirect_to super_admin_opportunity_path(@opportunity),
                alert: "Xero error: #{user_facing_xero_error(e)}"
  end

  def void_invoice
    if @invoice.legacy_stripe?
      @invoice.update!(status: "void")
    else
      XeroInvoiceService.void_invoice(@invoice)
    end
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Invoice voided."
  rescue StandardError => e
    redirect_to super_admin_opportunity_path(@opportunity),
                alert: "Error voiding invoice: #{user_facing_xero_error(e)}"
  end

  def resend_email
    if XeroInvoiceService.email_invoice!(@invoice)
      redirect_to super_admin_opportunity_path(@opportunity), notice: "Xero is re-sending the invoice email."
    else
      redirect_to super_admin_opportunity_path(@opportunity), alert: "Xero refused to send the email — check the Xero status page or send manually from Xero."
    end
  end

  def destroy
    @invoice.update!(status: "void") unless @invoice.void?
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Invoice voided."
  end

  private

  def set_opportunity
    @opportunity = Opportunity.find(params[:opportunity_id])
  end

  def set_invoice
    @invoice = @opportunity.invoices.find(params[:id])
  end

  # Reads the form's recipient picker — existing-contact checkboxes, an
  # optional inline new-contact, and a primary marker — and returns
  # [primary_contact, [additional_contacts...]]. Creates the inline contact if
  # supplied. Raises ArgumentError if no recipient was picked.
  def resolve_recipients!
    company = @opportunity.company
    raise ArgumentError, "Opportunity has no company; can't invoice." if company.nil?

    selected_ids = Array(params.dig(:invoice, :recipient_contact_ids)).reject(&:blank?).map(&:to_i)
    selected     = selected_ids.any? ? company.contacts.where(id: selected_ids).to_a : []

    new_attrs = params.dig(:invoice, :new_contact)&.permit(:name, :email, :phone)&.to_h || {}
    new_contact =
      if new_attrs[:name].to_s.strip.present? && new_attrs[:email].to_s.strip.present?
        company.contacts.create!(
          name:                new_attrs[:name].strip,
          email:               new_attrs[:email].strip,
          phone:               new_attrs[:phone].to_s.strip.presence,
          project_description: "Added via invoice for #{@opportunity.name}"
        )
      end

    candidates = selected.dup
    candidates << new_contact if new_contact

    raise ArgumentError, "Pick at least one recipient." if candidates.empty?

    primary_marker = params.dig(:invoice, :primary_contact_id).to_s
    primary =
      if primary_marker == "new" && new_contact
        new_contact
      elsif primary_marker.present? && primary_marker != "new"
        candidates.find { |c| c.id == primary_marker.to_i } || candidates.first
      else
        candidates.first
      end

    additional = candidates - [ primary ]
    [ primary, additional ]
  end

  # Xero exception messages dump the full HTTP response (headers + body),
  # which can be 5KB+ — too big for a cookie-stored flash. Log the full thing
  # server-side and return a short summary for the UI.
  def user_facing_xero_error(error)
    Rails.logger.error("[Xero] #{error.class}: #{error.message}")

    body = error.message[/Response body: (.*)\z/m, 1]
    if body && (parsed = JSON.parse(body) rescue nil)
      validation_msgs = parsed.dig("Elements", 0, "ValidationErrors")&.pluck("Message")
      return validation_msgs.join("; ").truncate(500) if validation_msgs.present?
      return parsed["Message"].to_s.truncate(500) if parsed["Message"].present?
    end

    error.message.to_s.truncate(500)
  end
end
