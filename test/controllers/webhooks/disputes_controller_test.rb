# frozen_string_literal: true

require "test_helper"

module Webhooks
  class DisputesControllerTest < ActionDispatch::IntegrationTest
    test "create returns 202 with valid payload" do
      payload = {
        event_type: "dispute.opened",
        occurred_at: "2026-02-02T10:00:00Z",
        dispute: {
          dispute_external_id: "dp_test",
          charge_external_id: "ch_001",
          status: "open",
          amount_cents: 5000,
          currency: "USD"
        }
      }

      post webhooks_disputes_url, params: payload, as: :json

      assert_response :accepted
      json = response.parsed_body
      assert_equal "accepted", json["status"]
    end

    test "create returns 422 when event_type missing" do
      payload = {
        occurred_at: "2026-02-02T10:00:00Z",
        dispute: {
          dispute_external_id: "dp_x",
          charge_external_id: "ch_001",
          status: "open",
          amount_cents: 1000,
          currency: "USD"
        }
      }

      post webhooks_disputes_url, params: payload, as: :json

      assert_response :unprocessable_entity
      json = response.parsed_body
      assert json["error"].present?
      assert_includes json["missing"], "event_type"
    end

    test "create returns 422 when dispute payload missing required keys" do
      payload = {
        event_type: "dispute.opened",
        occurred_at: "2026-02-02T10:00:00Z",
        dispute: {
          dispute_external_id: "dp_x",
          currency: "USD"
        }
      }

      post webhooks_disputes_url, params: payload, as: :json

      assert_response :unprocessable_entity
      json = response.parsed_body
      assert json["error"].present?
    end
  end
end
