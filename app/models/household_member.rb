class HouseholdMember < ApplicationRecord
  belongs_to :household
  belongs_to :user, optional: true
  has_many :program_memberships, dependent: :destroy
  has_many :passes, dependent: :destroy
  has_many :redemptions, dependent: :destroy

  enum :role, { owner: "owner", adult: "adult", child: "child" }, validate: true

  validates :first_name, :last_name, presence: true

  scope :active_members, -> { where(active: true) }

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def age_on(date = Date.current)
    return nil if date_of_birth.blank?

    d = date.to_date
    age = d.year - date_of_birth.year
    age -= 1 if d < date_of_birth.change(year: d.year)
    age
  end
end
