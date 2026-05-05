class LocationStaff < ApplicationRecord
  self.table_name = "location_staffs"

  belongs_to :location
  belongs_to :user

  # Invite form fields (not persisted).
  attr_accessor :email, :first_name, :last_name, :phone, :password, :password_confirmation

  enum :role, { owner: "owner", manager: "manager", staff: "staff" }, validate: true

  validates :user_id, uniqueness: { scope: :location_id }

  scope :active, -> { where(active: true) }
end
