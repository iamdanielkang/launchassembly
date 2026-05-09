class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable, :trackable

  enum :role, { client: 0, super_admin: 1 }

  belongs_to :contact, optional: true

  validates :contact, presence: true, if: :client?
end
