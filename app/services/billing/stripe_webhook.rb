module Billing
  class StripeWebhook
    def self.call(payload:, signature_header:)
      new(payload: payload, signature_header: signature_header).call
    end

    def initialize(payload:, signature_header:)
      @payload = payload
      @signature_header = signature_header
    end

    def call
      secret = ENV.fetch("STRIPE_WEBHOOK_SECRET", "")
      if secret.blank?
        Rails.logger.warn("STRIPE_WEBHOOK_SECRET missing; webhook not verified")
        return Result.skipped
      end

      event = ::Stripe::Webhook.construct_event(@payload, @signature_header, secret)
      handle(event)
      Result.handled(event.type)
    rescue JSON::ParserError
      Result.invalid_payload
    rescue ::Stripe::SignatureVerificationError
      Result.invalid_signature
    end

    private

    def handle(event)
      case event.type
      when "checkout.session.completed"
        on_checkout_completed(event.data.object)
      when "invoice.paid"
        on_invoice_paid(event.data.object)
      when "invoice.payment_failed"
        on_invoice_payment_failed(event.data.object)
      when "customer.subscription.created", "customer.subscription.updated"
        on_subscription_updated(event.data.object)
      when "customer.subscription.deleted"
        on_subscription_deleted(event.data.object)
      when "charge.refunded"
        on_charge_refunded(event.data.object)
      else
        Rails.logger.info("Unhandled Stripe event: #{event.type}")
      end
    end

    def on_checkout_completed(session)
      Enrollments::ActivateFromCheckout.call(checkout_session: session)
      enrollment = ProgramEnrollment.find_by(stripe_checkout_session_id: session.id)
      return unless enrollment&.active?

      child_members = enrollment.household.household_members.active_members.where(role: :child)
      Memberships::CreateForEnrollment.call(enrollment: enrollment, household_members: child_members)
    end

    def on_invoice_paid(invoice)
      subscription_id = invoice.subscription
      return if subscription_id.blank?

      enrollment = ProgramEnrollment.find_by(stripe_subscription_id: subscription_id)
      return unless enrollment

      enrollment.update!(status: :active, ends_at: subscription_period_end(subscription_id))
      record_payment_from_invoice(enrollment, invoice, :paid)
    end

    def on_invoice_payment_failed(invoice)
      subscription_id = invoice.subscription
      return if subscription_id.blank?

      enrollment = ProgramEnrollment.find_by(stripe_subscription_id: subscription_id)
      enrollment&.update!(status: :past_due)
    end

    def on_subscription_updated(subscription)
      enrollment = ProgramEnrollment.find_by(stripe_subscription_id: subscription.id)
      return unless enrollment

      status = map_subscription_status(subscription.status)
      enrollment.update!(
        status: status,
        ends_at: subscription_period_end_from_object(subscription)
      )
    end

    def on_subscription_deleted(subscription)
      enrollment = ProgramEnrollment.find_by(stripe_subscription_id: subscription.id)
      enrollment&.update!(status: :canceled, canceled_at: Time.current, ends_at: Time.current)
    end

    def on_charge_refunded(charge)
      payment = Payment.find_by(stripe_charge_id: charge.id)
      payment&.update!(status: :refunded, refunded_at: Time.zone.at(charge.created))
    end

    def record_payment_from_invoice(enrollment, invoice, payment_status)
      Payment.create!(
        program_enrollment: enrollment,
        purchaser_user: enrollment.purchaser_user,
        amount_cents: invoice.amount_paid,
        currency: invoice.currency.upcase,
        status: payment_status,
        payment_type: :invoice,
        stripe_invoice_id: invoice.id,
        stripe_payment_intent_id: invoice.payment_intent,
        paid_at: invoice_paid_at(invoice)
      )
    rescue ActiveRecord::RecordInvalid => e
      Rails.logger.warn("Payment mirror failed: #{e.message}")
    end

    def subscription_period_end(subscription_id)
      sub = ::Stripe::Subscription.retrieve(subscription_id)
      subscription_period_end_from_object(sub)
    rescue ::Stripe::StripeError
      nil
    end

    def subscription_period_end_from_object(subscription)
      return nil if subscription.current_period_end.blank?

      Time.zone.at(subscription.current_period_end)
    end

    def invoice_paid_at(invoice)
      ts = invoice.respond_to?(:status_transitions) ? invoice.status_transitions&.paid_at : nil
      Time.zone.at(ts || invoice.created)
    end

    def map_subscription_status(stripe_status)
      case stripe_status
      when "active", "trialing" then :active
      when "past_due", "unpaid" then :past_due
      when "canceled" then :canceled
      when "incomplete", "incomplete_expired" then :incomplete
      else :active
      end
    end

    class Result
      def self.handled(type)
        new(:handled, type)
      end

      def self.skipped
        new(:skipped, nil)
      end

      def self.invalid_payload
        new(:invalid_payload, nil)
      end

      def self.invalid_signature
        new(:invalid_signature, nil)
      end

      attr_reader :status, :event_type

      def initialize(status, event_type)
        @status = status
        @event_type = event_type
      end
    end
  end
end
