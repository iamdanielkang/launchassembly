class Portal::InvoicesController < Portal::BaseController
  def index
    @invoices = current_company.invoices.where.not(status: %w[draft void]).order("invoices.created_at DESC")
  end

  def show
    @invoice = current_company.invoices.where.not(status: %w[draft void]).find(params[:id])
  end
end
