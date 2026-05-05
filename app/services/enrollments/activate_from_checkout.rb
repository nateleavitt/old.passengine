module Enrollments
  class ActivateFromCheckout
    def self.call(checkout_session:)
      new(checkout_session:).call
    end

    def initialize(checkout_session:)
      @session = checkout_session
    end

    def call
      enrollment = ProgramEnrollment.find_by(stripe_checkout_session_id: @session.id)
      return Result.failure(["Enrollment not found for checkout session"]) unless enrollment

      customer_id = @session.customer
      subscription_id = @session.subscription

      enrollment.update!(
        status: :active,
        stripe_customer_id: customer_id,
        stripe_subscription_id: subscription_id,
        starts_at: Time.current,
        ends_at: subscription_end(@session),
        auto_renew: subscription_id.present?
      )

      sync_purchaser_stripe_customer(enrollment, customer_id)

      Result.success(enrollment: enrollment)
    end

    private

    def subscription_end(session)
      sub_id = session.subscription
      return nil if sub_id.blank?

      sub = Stripe::Subscription.retrieve(sub_id)
      Time.zone.at(sub.current_period_end)
    rescue Stripe::StripeError
      nil
    end

    def sync_purchaser_stripe_customer(enrollment, customer_id)
      return if customer_id.blank?

      enrollment.purchaser_user.update!(stripe_customer_id: customer_id) if enrollment.purchaser_user.stripe_customer_id.blank?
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
