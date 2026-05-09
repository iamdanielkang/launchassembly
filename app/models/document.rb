class Document < ApplicationRecord
  STATUSES = %w[draft shared signed void].freeze
  TYPES    = %w[generic nda ip_agreement tos].freeze

  belongs_to :contact
  belongs_to :opportunity

  has_many_attached :images

  validates :title, presence: true
  validates :body, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :document_type, inclusion: { in: TYPES }

  scope :active,         -> { where.not(status: "void") }
  scope :portal_visible, -> { where(status: %w[shared signed]) }

  def draft?    = status == "draft"
  def shared?   = status == "shared"
  def signed?   = status == "signed"
  def void?     = status == "void"
  def signable? = shared? && requires_signature?
end
