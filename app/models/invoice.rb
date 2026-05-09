class Invoice < ApplicationRecord
  STATUSES = %w[draft open paid void payment_failed].freeze

  belongs_to :contact
  belongs_to :opportunity

  validates :amount_cents, presence: true, numericality: { greater_than: 0 }
  validates :description, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :xero_invoice_id, uniqueness: true, allow_nil: true
  validates :stripe_invoice_id, uniqueness: true, allow_nil: true

  scope :draft, -> { where(status: "draft") }
  scope :open,  -> { where(status: "open") }

  def amount_dollars
    amount_cents / 100.0
  end

  # Prefer the Xero-hosted URL; fall back to the legacy Stripe URL for invoices
  # that pre-date the Xero migration.
  def hosted_url
    xero_online_invoice_url.presence || stripe_hosted_invoice_url.presence
  end

  def legacy_stripe?
    xero_invoice_id.blank? && stripe_invoice_id.present?
  end

  def draft? = status == "draft"
  def open?  = status == "open"
  def paid?  = status == "paid"
  def void?  = status == "void"
end
