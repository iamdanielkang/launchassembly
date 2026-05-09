class Opportunity < ApplicationRecord
  STAGES = %w[new contacted qualified proposal_sent negotiating won lost].freeze
  OPEN_STAGES   = %w[new contacted qualified proposal_sent negotiating].freeze
  CLOSED_STAGES = %w[won lost].freeze

  belongs_to :company
  belongs_to :contact, optional: true

  has_many :proposals, dependent: :destroy
  has_many :invoices,  dependent: :restrict_with_error
  has_many :documents, dependent: :destroy
  has_many :notes,     dependent: :destroy

  validates :name,  presence: true
  validates :stage, inclusion: { in: STAGES }

  scope :open,   -> { where(stage: OPEN_STAGES) }
  scope :closed, -> { where(stage: CLOSED_STAGES) }
  scope :won,    -> { where(stage: "won") }
  scope :lost,   -> { where(stage: "lost") }

  scope :for_contact, ->(contact) { where(contact_id: contact.id) }
  scope :for_company, ->(company) { where(company_id: company.id) }

  def open?   = OPEN_STAGES.include?(stage)
  def closed? = CLOSED_STAGES.include?(stage)
  def won?    = stage == "won"
  def lost?   = stage == "lost"

  def estimated_value_dollars
    return nil if estimated_value_cents.nil?
    estimated_value_cents / 100.0
  end

  def transition_to!(new_stage)
    raise ArgumentError, "unknown stage: #{new_stage}" unless STAGES.include?(new_stage)

    attrs = { stage: new_stage }
    attrs[:won_at]  = Time.current if new_stage == "won"  && won_at.blank?
    attrs[:lost_at] = Time.current if new_stage == "lost" && lost_at.blank?
    update!(attrs)
  end
end
