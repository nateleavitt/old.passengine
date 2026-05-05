class ProgramMembership < ApplicationRecord
  belongs_to :program_enrollment
  belongs_to :household_member
  has_many :passes, dependent: :destroy

  enum :status,
       {
         active: "active",
         inactive: "inactive",
         expired: "expired",
         ineligible: "ineligible"
       },
       validate: true

  delegate :program, to: :program_enrollment
end
