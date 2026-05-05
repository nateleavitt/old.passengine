module Memberships
  class CreateForEnrollment
    def self.call(enrollment:, household_members:)
      new(enrollment: enrollment, household_members: household_members).call
    end

    def initialize(enrollment:, household_members:)
      @enrollment = enrollment
      @members = Array(household_members)
    end

    def call
      created = []
      errors = []

      @members.each do |member|
        next unless member.household_id == @enrollment.household_id

        unless eligible_at_enrollment?(member)
          errors << "#{member.full_name} is not eligible for this program at enrollment."
          next
        end

        pm = ProgramMembership.find_or_initialize_by(
          program_enrollment: @enrollment,
          household_member: member
        )
        pm.assign_attributes(
          status: :active,
          eligible: true,
          ineligibility_reason: nil,
          starts_at: @enrollment.starts_at || Time.current,
          ends_at: @enrollment.ends_at
        )
        if pm.save
          created << pm
          Passes::GenerateForMembership.call(membership: pm)
        else
          errors.concat(pm.errors.full_messages)
        end
      end

      if errors.any? && created.empty?
        Result.failure(errors)
      else
        Result.success(memberships: created, errors: errors)
      end
    end

    private

    def eligible_at_enrollment?(member)
      @enrollment.program.program_locations.active_links.find_each do |pl|
        next if pl.min_age.blank? && pl.max_age.blank?
        next unless pl.at_enrollment?

        return false unless pl.age_eligible?(member, as_of: Time.current)
      end
      true
    end

    class Result
      def self.success(data = {})
        new(ok: true, data: data)
      end

      def self.failure(errors)
        new(ok: false, data: { errors: Array(errors) })
      end

      attr_reader :data

      def initialize(ok:, data:)
        @ok = ok
        @data = data
      end

      def success?
        @ok
      end

      def errors
        data[:errors] || []
      end
    end
  end
end
