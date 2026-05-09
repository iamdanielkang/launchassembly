class SuperAdmin::OpportunitiesController < SuperAdmin::BaseController
  before_action :set_opportunity, only: [ :show, :edit, :update, :destroy, :update_stage ]

  def index
    @opportunities = Opportunity.includes(:contact, :company).order(updated_at: :desc)
    @opportunities = @opportunities.where(stage: params[:stage]) if params[:stage].present?
    @grouped_by_stage = Opportunity::STAGES.each_with_object({}) do |stage, h|
      h[stage] = @opportunities.select { |o| o.stage == stage }
    end
    cookies[:opportunities_view] = params[:view] if %w[table kanban].include?(params[:view])
    @view = cookies[:opportunities_view].presence_in(%w[table kanban]) || "kanban"
  end

  def show
    @proposals = @opportunity.proposals.order(created_at: :desc)
    @invoices  = @opportunity.invoices.order(created_at: :desc)
    @documents = @opportunity.documents.order(created_at: :desc)
    @notes     = @opportunity.notes.includes(:user, :contact, :company).order(created_at: :desc)
  end

  def new
    @opportunity = build_scoped_opportunity
  end

  def create
    @opportunity = build_scoped_opportunity
    @opportunity.assign_attributes(resolved_opportunity_params)
    if @opportunity.save
      redirect_to super_admin_opportunity_path(@opportunity), notice: "Opportunity created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @opportunity.update(resolved_opportunity_params)
      redirect_to super_admin_opportunity_path(@opportunity), notice: "Opportunity updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @opportunity.destroy
    redirect_to super_admin_opportunities_path, notice: "Opportunity deleted."
  end

  def update_stage
    new_stage = params[:stage]
    unless Opportunity::STAGES.include?(new_stage)
      redirect_to super_admin_opportunity_path(@opportunity), alert: "Invalid stage." and return
    end

    @opportunity.transition_to!(new_stage)

    respond_to do |format|
      format.html { redirect_to super_admin_opportunity_path(@opportunity), notice: "Stage updated to #{new_stage.humanize}." }
      format.turbo_stream
    end
  end

  private

  def set_opportunity
    @opportunity = Opportunity.find(params[:id])
  end

  # Supports nested-resource routes:
  #   /super_admin/contacts/:contact_id/opportunities/new
  #   /super_admin/companies/:company_id/opportunities/new
  #   /super_admin/opportunities/new (top-level — manual contact/company selection)
  def build_scoped_opportunity
    opp = Opportunity.new
    if params[:contact_id].present?
      contact = Contact.find(params[:contact_id])
      opp.contact = contact
      opp.company = contact.company
    elsif params[:company_id].present?
      opp.company = Company.find(params[:company_id])
    end
    opp.stage = "new"
    opp
  end

  def opportunity_params
    params.require(:opportunity).permit(
      :name, :stage, :estimated_value_dollars, :close_date_estimate,
      :contact_id, :company_id, :new_company_name, :lost_reason
    )
  end

  # Translates the form's dollar input + optional inline-create company name
  # into model attributes.
  def resolved_opportunity_params
    attrs = opportunity_params.to_h

    if (dollars = attrs.delete(:estimated_value_dollars)).present?
      attrs[:estimated_value_cents] = (dollars.to_f * 100).round
    elsif attrs.key?(:estimated_value_dollars)
      attrs[:estimated_value_cents] = nil
    end

    new_company_name = attrs.delete(:new_company_name).to_s.strip
    if attrs[:company_id].blank? && new_company_name.present?
      company = Company.where("LOWER(name) = ?", new_company_name.downcase).first ||
                Company.create!(name: new_company_name)
      attrs[:company_id] = company.id
    end

    # If the contact on this opp isn't yet attached to any company, link them
    # to the opp's company. Lets the New Invoice form list them as a recipient.
    if attrs[:contact_id].present? && attrs[:company_id].present?
      contact = Contact.find_by(id: attrs[:contact_id])
      contact.update!(company_id: attrs[:company_id]) if contact && contact.company_id.blank?
    end

    attrs
  end
end
