class PublicContactsController < ApplicationController
  # Form ID pairs: when one form is submitted, also replace the other on the same page
  FORM_PAIRS = {
    "hero-contact-form" => "contact-form",
    "contact-form" => "hero-contact-form",
    "ai-hero-contact-form" => "ai-contact-form",
    "ai-contact-form" => "ai-hero-contact-form"
  }.freeze

  def create
    @contact = build_contact_from_params

    submitted_form_id = params[:form_id] || "contact-form"

    respond_to do |format|
      if @contact.save
        # Auto-resolve company from email domain (skip personal email domains).
        attach_company_from_email_domain(@contact)

        # Generate a unique event ID for Meta deduplication
        @event_id = generate_event_id

        # All side effects run in the background so the form response stays snappy.
        ContactMetaCapiJob.perform_later(
          @contact,
          event_id: @event_id,
          fbp: fbp_cookie,
          fbc: fbc_cookie,
          user_agent: client_user_agent,
          client_ip: client_ip,
          event_source_url: event_source_url
        )
        ContactNotificationJob.perform_later(@contact)
        ContactFollowUpJob.set(wait_until: 4.hours.from_now).perform_later(@contact)

        format.html { redirect_to root_path, notice: "Thanks! We'll be in touch soon." }
        format.turbo_stream {
          streams = []

          streams << turbo_stream.replace(
            "#{submitted_form_id}-wrapper",
            partial: "contacts/success",
            locals: {
              form_id: submitted_form_id,
              contact: @contact,
              event_id: @event_id,
              meta_pixel_data: meta_pixel_data(@contact),
              include_pixel: true
            }
          )

          paired_form_id = FORM_PAIRS[submitted_form_id]
          if paired_form_id
            streams << turbo_stream.replace(
              "#{paired_form_id}-wrapper",
              partial: "contacts/success",
              locals: {
                form_id: paired_form_id,
                contact: @contact,
                event_id: @event_id,
                meta_pixel_data: meta_pixel_data(@contact),
                include_pixel: false
              }
            )
          end

          render turbo_stream: streams
        }
      else
        format.html { redirect_to root_path, alert: "Please check your submission." }
        format.turbo_stream {
          render turbo_stream: turbo_stream.replace(
            "#{submitted_form_id}-wrapper",
            partial: "contacts/form",
            locals: {
              contact: @contact,
              form_id: submitted_form_id,
              field_prefix: submitted_form_id.gsub("-", "_").gsub("_form", ""),
              source: @contact.source || "home"
            }
          )
        }
      end
    end
  end

  private

  def build_contact_from_params
    attrs = contact_params.to_h
    email = attrs["email"].to_s.downcase.strip

    if email.present? && (existing = Contact.find_by(email: email))
      # Re-submission with the same email — merge new non-blank fields onto the
      # existing record so updates aren't silently dropped. project_description
      # always wins from the latest submission since each form fill is a new message.
      mergeable = attrs.except("email", "project_description").reject { |_, v| v.blank? }
      mergeable["project_description"] = attrs["project_description"] if attrs["project_description"].present?
      existing.assign_attributes(mergeable)
      return existing
    end

    Contact.new(attrs)
  end

  def attach_company_from_email_domain(contact)
    return if contact.company_id.present?
    return if contact.personal_email?
    return if contact.email_domain.blank?

    company = Company.find_or_create_by_domain!(contact.email_domain)
    contact.update!(company: company) if company
  end

  def contact_params
    # Old route param key was :lead — accept both for backward compatibility with
    # any cached landing pages still posting `lead[...]`. Prefer :contact if both.
    raw = params[:contact].presence || params[:lead] || ActionController::Parameters.new
    raw.permit(:name, :email, :phone, :project_description, :source)
  end

  def generate_event_id
    "lead_#{SecureRandom.uuid}"
  end

  def fbp_cookie
    cookies[:_fbp]
  end

  def fbc_cookie
    cookies[:_fbc]
  end

  def client_user_agent
    request.user_agent
  end

  def client_ip
    request.remote_ip
  end

  def event_source_url
    request.original_url
  end

  def meta_pixel_data(contact)
    data = {
      em: contact.email&.downcase&.strip,
      external_id: contact.id.to_s
    }

    if contact.phone.present?
      data[:ph] = normalize_phone_for_browser(contact.phone)
    end

    if contact.name.present?
      first_name = contact.name.split.first
      data[:fn] = first_name&.downcase&.strip if first_name.present?

      last_name = contact.name.split[1..-1]&.join(" ")
      data[:ln] = last_name&.downcase&.strip if last_name.present?
    end

    data.compact
  end

  def normalize_phone_for_browser(phone)
    digits = phone.to_s.gsub(/\D/, "")
    if digits.start_with?("0")
      digits = "61" + digits[1..-1]
    elsif !digits.start_with?("61") && digits.length <= 10
      digits = "61" + digits
    end
    digits
  end
end
