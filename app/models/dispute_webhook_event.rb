class DisputeWebhookEvent < ApplicationRecord
  validates :idempotency_key, presence: true, uniqueness: true
  validates :event_type, presence: true
  validates :occurred_at, presence: true
  validates :payload, presence: true
end

