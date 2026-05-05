module Webhooks
  class StripeController < ActionController::Base
    skip_forgery_protection

    def create
      payload = request.body.read
      sig_header = request.env["HTTP_STRIPE_SIGNATURE"]

      result = Billing::StripeWebhook.call(payload: payload, signature_header: sig_header)

      case result.status
      when :invalid_payload
        head :bad_request
      when :invalid_signature
        head :unauthorized
      else
        head :ok
      end
    end
  end
end
