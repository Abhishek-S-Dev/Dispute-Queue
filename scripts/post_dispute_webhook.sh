# scripts/post_dispute_webhook.sh
#!/usr/bin/env bash

curl -X POST http://localhost:3000/webhooks/disputes \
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