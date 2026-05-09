class SuperAdmin::ProposalsController < SuperAdmin::BaseController
  before_action :set_opportunity
  before_action :set_proposal, only: [ :show, :edit, :update, :share, :accept, :download ]
  before_action :guard_locked, only: [ :update, :share ]
  include MarkdownHelper

  def new
    @proposal = @opportunity.proposals.build
  end

  def create
    @proposal = @opportunity.proposals.build(proposal_params)
    @proposal.contact = @opportunity.contact
    if @proposal.save
      redirect_to edit_super_admin_opportunity_proposal_path(@opportunity, @proposal),
                  notice: "Proposal saved as a draft."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
    if @proposal.accepted?
      redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal),
                  alert: "Accepted proposals cannot be edited."
    end
  end

  def update
    if @proposal.update(proposal_params)
      redirect_to edit_super_admin_opportunity_proposal_path(@opportunity, @proposal),
                  notice: "Proposal updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def share
    @proposal.update!(status: "shared", shared_at: Time.current)
    @opportunity.transition_to!("proposal_sent") if @opportunity.open? && Opportunity::STAGES.index(@opportunity.stage) < Opportunity::STAGES.index("proposal_sent")
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Proposal shared with client."
  end

  def accept
    if @proposal.accepted?
      redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal), alert: "Proposal already accepted."
      return
    end

    unless @proposal.shared?
      redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal),
                  alert: "Share the proposal with the client before accepting."
      return
    end

    ProposalAcceptanceService.accept!(
      proposal:    @proposal,
      accepted_by: "super_admin",
      ip:          request.remote_ip
    )

    redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal),
                notice: "Proposal accepted. Opportunity stage moved to Won."
  rescue StandardError => e
    redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal), alert: "Error: #{e.message}"
  end

  def download
    pdf_data = ProposalPdfService.generate(@proposal)
    send_data pdf_data,
      filename: "proposal-#{@opportunity.contact&.name&.parameterize || "opportunity-#{@opportunity.id}"}-#{@proposal.id}.pdf",
      type: "application/pdf",
      disposition: "attachment"
  end

  def preview
    rendered = render_markdown(params[:body] || "")
    render html: rendered.html_safe, layout: false
  end

  private

  def set_opportunity
    @opportunity = Opportunity.find(params[:opportunity_id])
  end

  def set_proposal
    @proposal = @opportunity.proposals.find(params[:id])
  end

  def guard_locked
    return unless @proposal.accepted?

    redirect_to super_admin_opportunity_proposal_path(@opportunity, @proposal),
                alert: "Accepted proposals cannot be modified."
  end

  def proposal_params
    params.require(:proposal).permit(:title, :body, images: [])
  end
end
