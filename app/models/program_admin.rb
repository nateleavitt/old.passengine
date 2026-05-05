class ProgramAdmin < ApplicationRecord
  belongs_to :program
  belongs_to :user

  enum :role, { owner: "owner", admin: "admin", manager: "manager" }, validate: true

  validates :user_id, uniqueness: { scope: :program_id }

  scope :active, -> { where(active: true) }
end
