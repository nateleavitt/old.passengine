class User < ApplicationRecord
  has_secure_password

  has_many :program_admins, dependent: :destroy
  has_many :programs, through: :program_admins
  has_many :location_staffs, dependent: :destroy
  has_many :locations, through: :location_staffs
  has_many :owned_households, class_name: "Household", foreign_key: :owner_user_id, inverse_of: :owner_user, dependent: :destroy
  has_many :household_members, dependent: :destroy
  has_many :program_enrollments, foreign_key: :purchaser_user_id, inverse_of: :purchaser_user, dependent: :destroy
  has_many :payments, foreign_key: :purchaser_user_id, inverse_of: :purchaser_user, dependent: :destroy
  has_many :redemptions, foreign_key: :redeemed_by_user_id, inverse_of: :redeemed_by_user, dependent: :destroy

  enum :status, { active: "active", suspended: "suspended" }, validate: true

  normalizes :email, with: ->(e) { e.strip.downcase }

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, presence: true

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def program_admin_for?(program)
    program_admins.active.exists?(program: program)
  end

  def location_staff_for?(location)
    location_staffs.active.exists?(location: location)
  end

  def household_owner?
    owned_households.exists?
  end
end
