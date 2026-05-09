class SuperAdmin::CompaniesController < SuperAdmin::BaseController
  before_action :set_company, only: [ :show, :edit, :update, :destroy, :create_portal ]

  def index
    @companies = Company.includes(:contacts, :opportunities).ordered
  end

  def show
    @contacts      = @company.contacts.order(:name)
    @opportunities = @company.opportunities.includes(:contact).order(updated_at: :desc)
    @notes         = @company.notes.includes(:user, :contact, :opportunity).order(created_at: :desc)
    @lifetime_billed_cents = Invoice.joins(:opportunity)
                                    .where(opportunities: { company_id: @company.id }, status: "paid")
                                    .sum(:amount_cents)
  end

  def new
    @company = Company.new
  end

  def create
    @company = Company.new(company_params)
    if @company.save
      redirect_to super_admin_company_path(@company), notice: "Company created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @company.update(company_params)
      redirect_to super_admin_company_path(@company), notice: "Company updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @company.destroy
    redirect_to super_admin_companies_path, notice: "Company deleted."
  end

  def create_portal
    if @company.portal_enabled?
      redirect_to super_admin_company_path(@company), alert: "Portal already exists for this company."
      return
    end

    PortalAccountService.create_for_company!(@company)
    redirect_to super_admin_company_path(@company), notice: "Portal created."
  end

  private

  def set_company
    @company = Company.find(params[:id])
  end

  def company_params
    params.require(:company).permit(:name, :domain, :abn, :website)
  end
end
