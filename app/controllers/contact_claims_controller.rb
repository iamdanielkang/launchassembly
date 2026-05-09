class ContactClaimsController < ApplicationController
  layout "application"

  def show
    @contact = Contact.find_by(claim_token: params[:claim_token])

    if @contact.nil?
      render :invalid, status: :not_found
      return
    end

    @already_claimed = @contact.claimed?
    @contact.claim! unless @already_claimed
  end
end
