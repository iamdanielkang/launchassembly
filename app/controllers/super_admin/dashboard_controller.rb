class SuperAdmin::DashboardController < SuperAdmin::BaseController
  include ActionView::RecordIdentifier
  def index
    @contacts = Contact.includes(:company, :opportunities).order(created_at: :desc)
    @closed_won_cents = Opportunity.won.sum(:estimated_value_cents)
    @pipeline_cents   = Opportunity.open.where.not(estimated_value_cents: [nil, 0]).sum(:estimated_value_cents)
  end

  def update_contact
    @contact = Contact.find(params[:id])
    attrs = contact_params.to_h
    if attrs.key?("company_id")
      attrs["company_id"] = nil if attrs["company_id"].blank? || !attrs["company_id"].match?(/\A\d+\z/)
    end

    if @contact.update(attrs)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact }) }
        format.html { redirect_to super_admin_dashboard_path, alert: @contact.errors.full_messages.join(", ") }
      end
    end
  end

  def update_company
    @company = Company.find(params[:id])
    @contact = Contact.find(params[:contact_id])
    if @company.update(company_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path, alert: @company.errors.full_messages.join(", ") }
      end
    end
  end

  def create_company
    @contact = Contact.find(params[:contact_id])
    @company = Company.new(company_params)
    if @company.save
      @contact.update!(company: @company)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path, alert: @company.errors.full_messages.join(", ") }
      end
    end
  end

  def create_opportunity
    @contact = Contact.find(params[:contact_id])

    if params[:quick].present?
      company = resolve_or_create_company_for(@contact)
      name = @contact.project_description.present? ? @contact.project_description.truncate(60) : "#{@contact.name} project"
      @opportunity = Opportunity.new(name: name, contact: @contact, company: company)
    else
      attrs = opportunity_params.to_h

      if (dollars = attrs.delete(:estimated_value_dollars)).present?
        attrs[:estimated_value_cents] = (dollars.to_f * 100).round
      end

      new_company_name = attrs.delete(:new_company_name).to_s.strip
      if attrs[:company_id].blank? && new_company_name.present?
        company = Company.where("LOWER(name) = ?", new_company_name.downcase).first ||
                  Company.create!(name: new_company_name)
        attrs[:company_id] = company.id
      end

      attrs[:company_id] ||= @contact.company_id
      attrs[:contact_id] = @contact.id
      @opportunity = Opportunity.new(attrs)
    end

    if @opportunity.save
      @contact.update!(company_id: @opportunity.company_id) if @contact.company_id.blank? && @opportunity.company_id.present?
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact.reload }) }
        format.html { redirect_to super_admin_dashboard_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(dom_id(@contact, :dashboard), partial: "super_admin/dashboard/contact_row", locals: { contact: @contact, creating_opp: true, opportunity: @opportunity }) }
        format.html { redirect_to super_admin_dashboard_path, alert: @opportunity.errors.full_messages.join(", ") }
      end
    end
  end

  private

  def resolve_or_create_company_for(contact)
    return contact.company if contact.company.present?

    if contact.personal_email? || contact.email_domain.blank?
      Company.create!(name: contact.name)
    else
      Company.find_or_create_by_domain!(contact.email_domain)
    end
  end

  def contact_params
    params.require(:contact).permit(:name, :email, :phone, :project_description, :company_id, :lead_score)
  end

  def company_params
    params.require(:company).permit(:name, :domain, :abn, :website)
  end

  def opportunity_params
    params.require(:opportunity).permit(:name, :estimated_value_dollars, :new_company_name, :company_id)
  end
end
