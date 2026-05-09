class Portal::ProposalsController < Portal::BaseController
  def index
    @proposals = current_company.proposals
                                .where(status: %w[shared accepted])
                                .order(Arel.sql("COALESCE(proposals.shared_at, proposals.updated_at) DESC"))
  end

  def show
    @proposal = current_company.proposals.find(params[:id])

    unless @proposal.shared? || @proposal.accepted?
      redirect_to portal_root_path, alert: "No proposal available."
    end
  end

  def download
    @proposal = current_company.proposals.find(params[:id])

    unless @proposal.shared? || @proposal.accepted?
      redirect_to portal_root_path, alert: "No proposal available."
      return
    end

    pdf_data = ProposalPdfService.generate(@proposal)
    send_data pdf_data,
      filename: "proposal-#{current_company.name.parameterize}-#{@proposal.id}.pdf",
      type: "application/pdf",
      disposition: "attachment"
  end

  def accept
    @proposal = current_company.proposals.find(params[:id])

    if @proposal.accepted?
      redirect_to portal_proposal_path(@proposal), notice: "You've already accepted this proposal."
      return
    end

    unless @proposal.shared?
      redirect_to portal_root_path, alert: "This proposal isn't available to accept."
      return
    end

    ProposalAcceptanceService.accept!(
      proposal:    @proposal,
      accepted_by: "client",
      ip:          request.remote_ip
    )

    redirect_to portal_proposal_path(@proposal), notice: "Proposal accepted. Thanks!"
  rescue StandardError => e
    Rails.logger.error("[Portal::Proposals#accept] #{e.class}: #{e.message}")
    redirect_to portal_proposal_path(@proposal), alert: "We couldn't process the acceptance. Please contact us."
  end
end
