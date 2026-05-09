class Proposal < ApplicationRecord
  STATUSES     = %w[draft shared accepted].freeze
  ACCEPTED_BYS = %w[client super_admin].freeze

  belongs_to :contact
  belongs_to :opportunity

  has_many_attached :images

  validates :title, presence: true
  validates :body, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :accepted_by, inclusion: { in: ACCEPTED_BYS }, allow_nil: true

  def draft?    = status == "draft"
  def shared?   = status == "shared"
  def accepted? = status == "accepted"
end
