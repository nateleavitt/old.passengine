class ProgramEnrollment < ApplicationRecord
  belongs_to :program
  belongs_to :program_offering
  belongs_to :household
  belongs_to :purchaser_user, class_name: "User"
  has_many :program_memberships, dependent: :destroy
  has_many :payments, dependent: :destroy

  enum :status,
       {
         pending: "pending",
         active: "active",
         past_due: "past_due",
         canceled: "canceled",
         expired: "expired",
         incomplete: "incomplete"
       },
       validate: true
end
