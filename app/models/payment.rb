class Payment < ApplicationRecord
  belongs_to :program_enrollment
  belongs_to :purchaser_user, class_name: "User"

  enum :status, { pending: "pending", paid: "paid", failed: "failed", refunded: "refunded" }, validate: true

  enum :payment_type,
       {
         checkout: "checkout",
         renewal: "renewal",
         invoice: "invoice",
         refund: "refund"
       },
       validate: true

  validates :amount_cents, numericality: { only_integer: true }
  validates :currency, presence: true
end
