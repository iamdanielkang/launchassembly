class SuperAdmin::DocumentsController < SuperAdmin::BaseController
  before_action :set_opportunity
  before_action :set_document, only: [ :show, :edit, :update, :share, :void_document, :destroy, :download ]
  include MarkdownHelper

  TEMPLATES = {
    "nda"          => NdaMarkdownTemplateService,
    "ip_agreement" => IpAgreementMarkdownTemplateService,
    "tos"          => TermsOfServiceMarkdownTemplateService
  }.freeze

  def new
    @document = @opportunity.documents.build
    @document.contact = @opportunity.contact

    if (service = TEMPLATES[params[:template]])
      template = service.generate(contact: @opportunity.contact)
      @document.title = template[:title]
      @document.body  = template[:body]
      @document.document_type = params[:template]
    end

    if params[:copy_from_id].present?
      copy_from = Document.find(params[:copy_from_id])
      @document.title = copy_from.title
      @document.body = copy_from.body
      @document.document_type = copy_from.document_type
    end
  end

  def create
    @document = @opportunity.documents.build(document_params)
    @document.contact = @opportunity.contact

    if @document.save
      redirect_to super_admin_opportunity_path(@opportunity), notice: "Document created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    respond_to do |format|
      format.html
      format.pdf do
        pdf_data = DocumentPdfService.generate(@document)
        send_data pdf_data, filename: filename_for(@document),
                            type: "application/pdf",
                            disposition: "inline"
      end
    end
  end

  def edit
  end

  def update
    if @document.update(document_params)
      redirect_to super_admin_opportunity_path(@opportunity), notice: "Document updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def share
    @document.update!(status: "shared", shared_at: Time.current)
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Document shared with client."
  end

  def void_document
    @document.update!(status: "void")
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Document voided."
  end

  def destroy
    @document.destroy!
    redirect_to super_admin_opportunity_path(@opportunity), notice: "Document deleted."
  end

  def download
    pdf_data = DocumentPdfService.generate(@document)
    send_data pdf_data,
      filename: filename_for(@document),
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

  def set_document
    @document = @opportunity.documents.find(params[:id])
  end

  def document_params
    params.require(:document).permit(:title, :body, :document_type, :requires_signature, images: [])
  end

  def filename_for(document)
    contact_part = document.contact&.name&.parameterize || "opportunity-#{@opportunity.id}"
    "#{document.title.parameterize}-#{contact_part}-#{document.id}.pdf"
  end
end
