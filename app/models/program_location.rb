class ProgramLocation < ApplicationRecord
  belongs_to :program
  belongs_to :location

  enum :status, { invited: "invited", active: "active", inactive: "inactive" }, validate: true
  enum :age_rule_type, { at_enrollment: "at_enrollment", at_redemption: "at_redemption" }, validate: true

  validates :program_id, uniqueness: { scope: :location_id }

  scope :active_links, -> { where(status: :active) }

  def age_eligible?(member, as_of: Time.current)
    return true if min_age.blank? && max_age.blank?

    age = member.age_on(as_of.to_date)
    return false if age.nil?

    if min_age.present? && age < min_age
      return false
    end
    if max_age.present? && age > max_age
      return false
    end

    true
  end
end
