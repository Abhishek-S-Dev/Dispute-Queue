class CreateDisputeWebhookEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :dispute_webhook_events do |t|
      t.string :idempotency_key, null: false
      t.string :event_type, null: false
      t.datetime :occurred_at, null: false

      t.string :dispute_external_id
      t.string :charge_external_id

      t.jsonb :payload, null: false, default: {}

      t.datetime :processed_at
      t.text :processing_error

      t.timestamps
    end

    add_index :dispute_webhook_events, :idempotency_key, unique: true
    add_index :dispute_webhook_events, :occurred_at
    add_index :dispute_webhook_events, :dispute_external_id
  end
end

