class Contact < ApplicationRecord
  SOURCES = %w[home ai].freeze

  PERSONAL_EMAIL_DOMAINS = %w[
    gmail.com
    outlook.com
    icloud.com
    yahoo.com
    yahoo.com.au
    hotmail.com
    protonmail.com
    live.com
    me.com
    bigpond.com
  ].freeze

  belongs_to :company, optional: true

  has_one :user, dependent: :destroy
  has_many :notes, dependent: :destroy
  has_many :opportunities, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :documents, dependent: :destroy
  has_many :proposals, dependent: :destroy

  before_create :generate_claim_token

  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :project_description, presence: true
  validates :source, inclusion: { in: SOURCES }, allow_nil: true
  validates :lead_score, inclusion: { in: 1..4 }, allow_nil: true

  scope :archived, -> { where.not(archived_at: nil) }
  scope :active,   -> { where(archived_at: nil) }

  def archived?
    archived_at.present?
  end

  def archive!(at: Time.current)
    return false if archived?
    update!(archived_at: at)
  end

  def unarchive!
    update!(archived_at: nil)
  end

  def claimed?
    claimed_at.present?
  end

  def claim!(at: Time.current)
    return false if claimed?
    update!(claimed_at: at)
  end

  def email_domain
    email.to_s.split("@", 2).last&.downcase
  end

  def personal_email?
    PERSONAL_EMAIL_DOMAINS.include?(email_domain)
  end

  private

  def generate_claim_token
    return if claim_token.present?
    loop do
      candidate = SecureRandom.alphanumeric(6)
      unless Contact.where(claim_token: candidate).exists?
        self.claim_token = candidate
        break
      end
    end
  end
end
