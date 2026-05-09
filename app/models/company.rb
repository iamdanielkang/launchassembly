class Company < ApplicationRecord
  has_many :contacts,      dependent: :nullify
  has_many :opportunities, dependent: :nullify
  has_many :notes,         dependent: :destroy
  has_many :proposals,     through: :opportunities
  has_many :invoices,      through: :opportunities
  has_many :documents,     through: :opportunities

  validates :name, presence: true
  validates :domain, uniqueness: true, allow_nil: true

  before_validation :normalize_domain

  scope :ordered, -> { order(Arel.sql("LOWER(name) ASC")) }

  def display_name
    name
  end

  # Find a Company by domain or build a new one with a sensible default name.
  # Returns the Company (created or existing); call .persisted? to check.
  def self.find_or_create_by_domain!(domain, fallback_name: nil)
    domain = domain.to_s.downcase.strip
    return nil if domain.blank?

    existing = where(domain: domain).first
    return existing if existing

    create!(domain: domain, name: fallback_name.presence || name_from_domain(domain))
  end

  def self.name_from_domain(domain)
    domain.to_s.split(".").first.to_s.split("-").map(&:capitalize).join(" ")
  end

  private

  def normalize_domain
    self.domain = domain.to_s.downcase.strip if domain.present?
  end
end
