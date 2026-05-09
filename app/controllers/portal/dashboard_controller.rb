class Portal::DashboardController < Portal::BaseController
  def index
    @opportunities = current_company.opportunities
                                    .includes(:proposals, :invoices, :documents)
                                    .order(updated_at: :desc)

    # Kept for any layout/nav that still references them, but the view itself
    # renders client-visible items grouped by opportunity.
    @invoices  = current_company.invoices.where.not(status: %w[draft void]).order("invoices.created_at DESC")
    @documents = current_company.documents.portal_visible.order("documents.created_at DESC")
  end
end
