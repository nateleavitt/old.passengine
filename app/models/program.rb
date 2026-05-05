class Program < ApplicationRecord
  has_many :program_admins, dependent: :destroy
  has_many :admins, through: :program_admins, source: :user
  has_many :program_offerings, dependent: :destroy
  has_many :program_locations, dependent: :destroy
  has_many :locations, through: :program_locations
  has_many :program_enrollments, dependent: :destroy
  has_many :passes, dependent: :destroy
  has_many :redemptions, dependent: :destroy

  enum :status, { draft: "draft", active: "active", archived: "archived" }, validate: true

  validates :name, presence: true
  validates :subdomain,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: /\A[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\z/, message: "must be a valid subdomain" }

  scope :for_subdomain, ->(sub) { where(subdomain: sub.to_s.downcase) }

  def self.find_by_request_host(host)
    return nil if host.blank?

    subdomain = host.split(".").first
    return nil if subdomain.blank? || %w[www passengine app].include?(subdomain)

    find_by(subdomain: subdomain.downcase)
  end
end
