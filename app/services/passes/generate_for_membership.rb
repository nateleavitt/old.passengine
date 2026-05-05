module Passes
  class GenerateForMembership
    def self.call(membership:, pass_kind: :monthly, valid_from: nil, valid_until: nil, redemption_limit: nil)
      new(
        membership: membership,
        pass_kind: pass_kind,
        valid_from: valid_from,
        valid_until: valid_until,
        redemption_limit: redemption_limit
      ).call
    end

    def initialize(membership:, pass_kind:, valid_from:, valid_until:, redemption_limit:)
      @membership = membership
      @pass_kind = pass_kind
      @valid_from = valid_from
      @valid_until = valid_until
      @redemption_limit = redemption_limit
    end

    def call
      return Result.failure(["Membership must be active"]) unless @membership.active?

      enrollment = @membership.program_enrollment
      from = @valid_from || enrollment.starts_at || Time.current
      until_time = @valid_until || enrollment.ends_at || from.end_of_month.end_of_day

      limit = @redemption_limit
      limit ||= default_redemption_limit

      pass = Pass.create!(
        program_membership: @membership,
        program: @membership.program,
        household_member: @membership.household_member,
        pass_kind: @pass_kind,
        valid_from: from,
        valid_until: until_time,
        redemption_limit: limit,
        redemption_count: 0,
        status: :active
      )

      Result.success(pass: pass)
    rescue ActiveRecord::RecordInvalid => e
      Result.failure(e.record.errors.full_messages)
    end

    private

    def default_redemption_limit
      case @pass_kind.to_s
      when "single_use" then 1
      when "monthly" then 4
      when "unlimited" then nil
      else 1
      end
    end

    class Result
      def self.success(data = {})
        new(ok: true, data: data, errors: [])
      end

      def self.failure(errors)
        new(ok: false, data: {}, errors: Array(errors))
      end

      attr_reader :data, :errors

      def initialize(ok:, data:, errors:)
        @ok = ok
        @data = data
        @errors = errors
      end

      def success?
        @ok
      end
    end
  end
end
