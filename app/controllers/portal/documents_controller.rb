class Portal::DocumentsController < Portal::BaseController
  include MarkdownHelper

  def index
    @documents = current_company.documents.portal_visible.order("documents.created_at DESC")
  end

  def show
    @document = current_company.documents.portal_visible.find(params[:id])
  end

  def sign
    @document = current_company.documents.portal_visible.find(params[:id])
    return redirect_to portal_document_path(@document), alert: "This document does not require a signature." unless @document.requires_signature?
    redirect_to portal_document_path(@document), alert: "This document has already been signed." if @document.signed?
  end

  def execute
    @document = current_company.documents.portal_visible.find(params[:id])

    if @document.signed?
      redirect_to portal_document_path(@document), alert: "This document has already been signed."
      return
    end

    unless @document.signable?
      redirect_to portal_document_path(@document), alert: "This document cannot be signed."
      return
    end

    @document.update!(
      signee_name: params[:signee_name],
      signed_at: Time.current,
      signed_ip: request.remote_ip,
      status: "signed"
    )

    redirect_to portal_document_path(@document), notice: "Document signed successfully."
  end

  def download
    @document = current_company.documents.portal_visible.find(params[:id])
    pdf_data = DocumentPdfService.generate(@document)
    send_data pdf_data, filename: "#{@document.title.parameterize}-#{current_company.name.parameterize}-#{@document.id}.pdf",
                        type: "application/pdf",
                        disposition: "attachment"
  end
end
