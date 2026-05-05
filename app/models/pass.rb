class Pass < ApplicationRecord
  self.table_name = "passes"

  belongs_to :program_membership
  belongs_to :program
  belongs_to :household_member
  has_many :redemptions, dependent: :destroy

  enum :pass_kind,
       {
         monthly: "monthly",
         single_use: "single_use",
         unlimited: "unlimited",
         scheduled: "scheduled"
       },
       validate: true

  enum :status, { active: "active", used_up: "used_up", expired: "expired", void: "void" }, validate: true

  validates :redemption_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :public_code, uniqueness: { allow_blank: true }

  before_validation :assign_public_code, on: :create

  scope :currently_valid, lambda {
    where(status: :active)
      .where("valid_from <= ? AND valid_until >= ?", Time.current, Time.current)
  }

  def self.find_by_public_code(code)
    where(public_code: code.to_s.strip).first
  end

  def redeemable?
    active? && Time.current.between?(valid_from, valid_until) && !redemption_limit_reached?
  end

  def redemption_limit_reached?
    return false if pass_kind == "unlimited"
    return false if redemption_limit.nil?

    redemption_count >= redemption_limit
  end

  private

  def assign_public_code
    self.public_code ||= loop do
      candidate = SecureRandom.alphanumeric(10).upcase
      break candidate unless self.class.exists?(public_code: candidate)
    end
  end
end
