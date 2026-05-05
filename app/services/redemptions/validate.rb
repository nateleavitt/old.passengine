module Redemptions
  class Validate
    def self.call(pass:, location:, at: Time.current)
      new(pass: pass, location: location, at: at).call
    end

    def initialize(pass:, location:, at:)
      @pass = pass
      @location = location
      @at = at
    end

    def call
      errors = []
      errors << "Pass not found" unless @pass
      return Result.new(false, errors) if errors.any?

      errors << "Pass is not active" unless @pass.active?
      errors << "Pass is outside its valid window" unless @at.between?(@pass.valid_from, @pass.valid_until)
      errors << "Redemption limit reached" if @pass.redemption_limit_reached?

      membership = @pass.program_membership
      errors << "Membership is not active" unless membership&.active?

      program_location = ProgramLocation.find_by(program: @pass.program, location: @location)
      unless program_location&.active?
        errors << "Location does not participate in this program (or link is inactive)"
      end

      if program_location&.at_redemption?
        member = @pass.household_member
        unless program_location.age_eligible?(member, as_of: @at)
          errors << "Member does not meet age requirements for this location"
        end
      end

      Result.new(errors.empty?, errors.uniq)
    end

    class Result
      attr_reader :errors

      def initialize(ok, errors)
        @ok = ok
        @errors = errors
      end

      def success?
        @ok
      end
    end
  end
end
