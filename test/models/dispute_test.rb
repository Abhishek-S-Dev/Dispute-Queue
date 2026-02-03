# frozen_string_literal: true

require "test_helper"

class DisputeTest < ActiveSupport::TestCase
  test "closed? is true for won" do
    d = disputes(:one)
    d.update!(status: :won, closed_at: Time.current)
    assert d.closed?
  end

  test "closed? is true for lost" do
    d = disputes(:one)
    d.update!(status: :lost, closed_at: Time.current)
    assert d.closed?
  end

  test "closed? is false for open" do
    d = disputes(:one)
    assert_not d.closed?
  end

  test "can_transition_to from open to needs_evidence" do
    d = disputes(:one)
    assert d.can_transition_to?("needs_evidence")
  end

  test "can_transition_to from open to awaiting_decision" do
    d = disputes(:one)
    assert d.can_transition_to?("awaiting_decision")
  end

  test "cannot transition from open to won" do
    d = disputes(:one)
    assert_not d.can_transition_to?("won")
  end

  test "transition_to! updates status and creates case_action" do
    d = disputes(:one)
    assert_equal "open", d.status

    d.transition_to!("needs_evidence", actor: "test@example.com", note: "Collecting docs")

    d.reload
    assert_equal "needs_evidence", d.status
    assert_equal 1, d.case_actions.where(action: "transition").count
    assert_equal "test@example.com", d.case_actions.last.actor
  end

  test "transition_to! to won sets closed_at" do
    d = disputes(:two)
    d.transition_to!("won", actor: "admin@example.com")

    d.reload
    assert d.closed?
    assert d.closed_at.present?
  end
end
