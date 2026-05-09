class ProposalAcceptanceService
  # Marks a proposal as accepted and transitions the opportunity to the "won"
  # stage. Invoicing is a separate, manual workflow on the opportunity.
  def self.accept!(proposal:, accepted_by:, ip: nil)
    raise ArgumentError, "accepted_by must be 'client' or 'super_admin'" unless Proposal::ACCEPTED_BYS.include?(accepted_by)

    Proposal.transaction do
      proposal.update!(
        status:      "accepted",
        accepted_at: Time.current,
        accepted_by: accepted_by,
        accepted_ip: ip
      )

      proposal.opportunity.transition_to!("won") unless proposal.opportunity.won?
    end

    proposal
  end
end
