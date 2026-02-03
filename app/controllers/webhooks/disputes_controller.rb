class Webhooks::DisputesController < ActionController::Base
  skip_before_action :verify_authenticity_token

  def create
    payload = params.to_unsafe_h

    required_keys = %w[event_type occurred_at dispute]
    unless required_keys.all? { |k| payload.key?(k) }
      return render json: { error: "invalid payload", missing: required_keys - payload.keys }, status: :unprocessable_entity
    end

    dispute = payload["dispute"].is_a?(Hash) ? payload["dispute"] : {}
    required_dispute_keys = %w[charge_external_id dispute_external_id amount_cents currency status]
    unless required_dispute_keys.all? { |k| dispute.key?(k) }
      return render json: { error: "invalid dispute payload", missing: required_dispute_keys - dispute.keys }, status: :unprocessable_entity
    end

    begin
      Time.iso8601(payload["occurred_at"].to_s)
    rescue ArgumentError
      return render json: { error: "invalid occurred_at" }, status: :unprocessable_entity
    end

    DisputeWebhookJob.perform_later(payload)

    render json: { status: "accepted" }, status: :accepted
  end
end