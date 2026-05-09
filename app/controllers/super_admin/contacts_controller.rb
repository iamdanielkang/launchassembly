class SuperAdmin::ContactsController < SuperAdmin::BaseController
  before_action :set_contact, only: [ :show, :edit, :update, :destroy, :notes_panel, :archive, :unarchive ]

  def index
    @contacts = Contact.includes(:notes, :company, :opportunities).order(created_at: :desc)
    case params[:filter]
    when "archived"
      @contacts = @contacts.archived
    else
      @contacts = @contacts.active
    end
  end

  def show
    @notes         = @contact.notes.includes(:user).order(created_at: :desc)
    @opportunities = @contact.opportunities.includes(:company).order(updated_at: :desc)
    @note          = Note.new
  end

  def new
    @contact = Contact.new
  end

  def create
    @contact = Contact.new(contact_params)
    attach_company_from_email_domain(@contact)
    if @contact.save
      redirect_to super_admin_contact_path(@contact), notice: "Contact created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @contact.update(contact_params)
      respond_to do |format|
        format.html { redirect_to super_admin_contact_path(@contact), notice: "Contact updated." }
        format.turbo_stream
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @contact.destroy
    redirect_to super_admin_contacts_path, notice: "Contact deleted."
  end

  def archive
    @contact.archive!
    redirect_to super_admin_contact_path(@contact), notice: "Contact archived."
  end

  def unarchive
    @contact.unarchive!
    redirect_to super_admin_contact_path(@contact), notice: "Contact unarchived."
  end

  def notes_panel
    render layout: false
  end

  private

  def set_contact
    @contact = Contact.find(params[:id])
  end

  def contact_params
    params.require(:contact).permit(:name, :email, :phone, :project_description, :company_id, :source, :lead_score)
  end

  # When a super-admin creates a contact by hand, run the same domain-based
  # company auto-resolve as the public form.
  def attach_company_from_email_domain(contact)
    return if contact.company_id.present?
    return if contact.email.blank?
    return if contact.personal_email?

    company = Company.find_or_create_by_domain!(contact.email_domain)
    contact.company = company if company
  end
end
