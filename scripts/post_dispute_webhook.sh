#!/usr/bin/env bash
# Send sample dispute webhook events to the local app.
# Prerequisites: Rails server and Sidekiq running; run `rails charges:seed` and `rails users:seed` first.

BASE_URL="${BASE_URL:-http://localhost:3000}"

echo "1. dispute.opened (create dispute dp_001 on charge ch_001)"
curl -s -X POST "$BASE_URL/webhooks/disputes" \
  -H "Content-Type: application/json" \
  -d '{
    "event_type": "dispute.opened",
    "occurred_at": "2026-02-02T10:00:00Z",
    "dispute": {
      "dispute_external_id": "dp_001",
      "charge_external_id": "ch_001",
      "status": "open",
      "amount_cents": 10000,
      "currency": "USD"
    }
  }'
echo ""

echo "2. dispute.updated (move to needs_evidence)"
curl -s -X POST "$BASE_URL/webhooks/disputes" \
  -H "Content-Type: application/json" \
  -d '{
    "event_type": "dispute.updated",
    "occurred_at": "2026-02-02T11:00:00Z",
    "dispute": {
      "dispute_external_id": "dp_001",
      "charge_external_id": "ch_001",
      "status": "needs_evidence",
      "amount_cents": 10000,
      "currency": "USD"
    }
  }'
echo ""

echo "3. dispute.closed (won)"
curl -s -X POST "$BASE_URL/webhooks/disputes" \
  -H "Content-Type: application/json" \
  -d '{
    "event_type": "dispute.closed",
    "occurred_at": "2026-02-05T14:00:00Z",
    "dispute": {
      "dispute_external_id": "dp_001",
      "charge_external_id": "ch_001",
      "status": "won",
      "amount_cents": 10000,
      "currency": "USD"
    }
  }'
echo ""

echo "4. Second dispute (dp_002) – opened and later closed as lost"
curl -s -X POST "$BASE_URL/webhooks/disputes" \
  -H "Content-Type: application/json" \
  -d '{
    "event_type": "dispute.opened",
    "occurred_at": "2026-02-03T09:00:00Z",
    "dispute": {
      "dispute_external_id": "dp_002",
      "charge_external_id": "ch_002",
      "status": "open",
      "amount_cents": 25500,
      "currency": "USD"
    }
  }'
echo ""

curl -s -X POST "$BASE_URL/webhooks/disputes" \
  -H "Content-Type: application/json" \
  -d '{
    "event_type": "dispute.closed",
    "occurred_at": "2026-02-10T16:00:00Z",
    "dispute": {
      "dispute_external_id": "dp_002",
      "charge_external_id": "ch_002",
      "status": "lost",
      "amount_cents": 25500,
      "currency": "USD"
    }
  }'
echo ""

echo "Done. Check the Dispute Queue UI and Sidekiq dashboard."
