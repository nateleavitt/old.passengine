class Redemption < ApplicationRecord
  belongs_to :pass, class_name: "Pass", foreign_key: :pass_id, inverse_of: :redemptions
  belongs_to :program
  belongs_to :location
  belongs_to :household_member
  belongs_to :redeemed_by_user, class_name: "User"

  enum :status, { approved: "approved", denied: "denied", reversed: "reversed" }, validate: true

  validates :redeemed_at, presence: true
end
