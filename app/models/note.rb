class Note < ApplicationRecord
  belongs_to :user
  belongs_to :contact,     optional: true
  belongs_to :company,     optional: true
  belongs_to :opportunity, optional: true

  validates :body, presence: true
  validate  :attached_to_something

  scope :for_contact,     ->(c) { where(contact_id: c.id) }
  scope :for_company,     ->(c) { where(company_id: c.id) }
  scope :for_opportunity, ->(o) { where(opportunity_id: o.id) }

  private

  def attached_to_something
    return if contact_id.present? || company_id.present? || opportunity_id.present?
    errors.add(:base, "must be attached to a contact, company, or opportunity")
  end
end
