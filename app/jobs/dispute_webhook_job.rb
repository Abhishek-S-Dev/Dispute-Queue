class DisputeWebhookJob < ApplicationJob
  queue_as :default

  def perform(payload)
    dispute_data = payload.fetch("dispute")
    event_type = payload.fetch("event_type").to_s
    occurred_at = Time.iso8601(payload.fetch("occurred_at").to_s)

    idempotency_key = build_idempotency_key(event_type:, occurred_at:, dispute_data:)

    event =
      DisputeWebhookEvent.create!(
        idempotency_key:,
        event_type:,
        occurred_at:,
        dispute_external_id: dispute_data["dispute_external_id"],
        charge_external_id: dispute_data["charge_external_id"],
        payload:
      )

    charge = Charge.find_by!(external_id: dispute_data["charge_external_id"])
    dispute = Dispute.find_or_initialize_by(external_id: dispute_data["dispute_external_id"])

    Dispute.transaction do
      dispute.lock! if dispute.persisted?

      last_event_at =
        dispute.external_payload["last_event_at"] &&
          Time.iso8601(dispute.external_payload["last_event_at"].to_s)

      # Out-of-order protection: only apply if this is >= the latest applied external event
      if last_event_at && occurred_at < last_event_at
        event.update!(processed_at: Time.current)
        return
      end

      dispute.assign_attributes(
        charge:,
        status: map_status(dispute_data["status"]),
        amount_cents: dispute_data["amount_cents"],
        currency: dispute_data["currency"],
        opened_at: dispute.opened_at || occurred_at,
        closed_at: final_status?(dispute_data["status"]) ? occurred_at : dispute.closed_at,
        external_payload: dispute.external_payload.merge(
          "last_event_at" => occurred_at.iso8601,
          "last_event_type" => event_type,
          "last_payload" => payload
        )
      )

      dispute.save!

      CaseAction.create!(
        dispute:,
        actor: "system",
        action: event_type,
        note: "Processed webhook event",
        details: payload
      )

      event.update!(processed_at: Time.current)
    end
  rescue ActiveRecord::RecordNotUnique
    # Duplicate delivery (idempotency key collision) — safe to ignore.
    nil
  rescue => e
    DisputeWebhookEvent.where(idempotency_key: idempotency_key).update_all(processing_error: e.message) if defined?(idempotency_key)
    raise
  end

  private

  def map_status(status)
    status.to_s
  end

  def final_status?(status)
    %w[won lost].include?(status)
  end

  def build_idempotency_key(event_type:, occurred_at:, dispute_data:)
    # Tradeoff: simple, deterministic key without requiring an upstream event id.
    # This dedupes exact re-deliveries of the same logical event and keeps ordering based on occurred_at.
    [
      "v1",
      event_type,
      occurred_at.utc.iso8601(6),
      dispute_data["dispute_external_id"],
      dispute_data["status"],
      dispute_data["amount_cents"],
      dispute_data["currency"],
      dispute_data["charge_external_id"]
    ].join(":")
  end
end