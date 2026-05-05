class Location < ApplicationRecord
  has_many :program_locations, dependent: :destroy
  has_many :programs, through: :program_locations
  has_many :location_staffs, dependent: :destroy
  has_many :staff_users, through: :location_staffs, source: :user
  has_many :redemptions, dependent: :destroy

  enum :status, { pending: "pending", active: "active", inactive: "inactive" }, validate: true

  validates :name, presence: true

  def full_address
    [address_line_1, address_line_2, city, state, postal_code, country].compact_blank.join(", ")
  end
end
