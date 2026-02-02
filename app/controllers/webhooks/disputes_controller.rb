class Webhooks::DisputesController < ActionController::Base
  skip_before_action :verify_authenticity_token

  def create
    payload = params.to_unsafe_h

    required_keys = %w[event_type occurred_at dispute]
    unless required_keys.all? { |k| payload.key?(k) }
      return render json: { error: "invalid payload" }, status: :unprocessable_entity
    end

    DisputeWebhookJob.perform_async(payload)

    render json: { status: "accepted" }, status: :accepted
  end
end