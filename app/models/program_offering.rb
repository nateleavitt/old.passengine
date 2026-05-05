class ProgramOffering < ApplicationRecord
  belongs_to :program
  has_many :program_enrollments, dependent: :restrict_with_error

  enum :billing_type, { one_time: "one_time", monthly: "monthly", annual: "annual" }, validate: true

  validates :name, presence: true
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :currency, presence: true

  def price_dollars
    price_cents.to_f / 100
  end
end
