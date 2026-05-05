class Household < ApplicationRecord
  belongs_to :owner_user, class_name: "User"
  has_many :household_members, dependent: :destroy
  has_many :program_enrollments, dependent: :destroy

  enum :status, { active: "active", archived: "archived" }, validate: true

  validates :name, presence: true
end
