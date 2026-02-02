class DisputeWebhookJob < ApplicationJob
  queue_as :default

  def perform(payload)
    dispute_data = payload["dispute"]
    event_type   = payload["event_type"]
    occurred_at  = Time.parse(payload["occurred_at"])

    charge = Charge.find_by!(external_id: dispute_data["charge_external_id"])

    dispute = Dispute.find_or_initialize_by(
      external_id: dispute_data["dispute_external_id"]
    )

    last_event_at =
      dispute.external_payload["last_event_at"] &&
      Time.parse(dispute.external_payload["last_event_at"])

    return if last_event_at && occurred_at < last_event_at

    # APPLY UPDATE
    dispute.assign_attributes(
      charge: charge,
      status: map_status(dispute_data["status"]),
      amount_cents: dispute_data["amount_cents"],
      currency: dispute_data["currency"],
      opened_at: dispute.opened_at || occurred_at,
      closed_at: final_status?(dispute_data["status"]) ? occurred_at : nil,
      external_payload: payload.merge("last_event_at" => occurred_at.iso8601)
    )

    dispute.save!

    CaseAction.create!(
      dispute: dispute,
      actor: "system",
      action: event_type,
      note: "Processed webhook event",
      details: payload
    )
  end

  private

  def map_status(status)
    status.to_s
  end

  def final_status?(status)
    %w[won lost].include?(status)
  end
end