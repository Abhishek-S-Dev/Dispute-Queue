# app/models/dispute.rb
class Dispute < ApplicationRecord
  belongs_to :charge
  has_many :case_actions, dependent: :destroy
  has_many :evidences, dependent: :destroy

  enum status: {
    open: 0,
    needs_evidence: 1,
    awaiting_decision: 2,
    won: 3,
    lost: 4
  }

  validates :external_id, presence: true, uniqueness: true
  validates :status, presence: true
  validates :amount_cents, presence: true
  validates :currency, presence: true

  def closed?
    won? || lost?
  end

  def can_transition_to?(new_status)
    case status
    when "open"
      %w[needs_evidence awaiting_decision].include?(new_status)
    when "needs_evidence"
      %w[awaiting_decision].include?(new_status)
    when "awaiting_decision"
      %w[won lost].include?(new_status)
    when "won", "lost"
      new_status == "reopened"
    when "reopened"
      %w[needs_evidence awaiting_decision].include?(new_status)
    else
      false
    end
  end

  def transition_to!(new_status, actor:, note: nil)
    raise ArgumentError, "Invalid transition" unless can_transition_to?(new_status)

    transaction do
      update!(
        status: new_status,
        closed_at: %w[won lost].include?(new_status) ? Time.current : nil
      )

      case_actions.create!(
        actor: actor,
        action: "transition",
        note: note,
        details: { from: status, to: new_status }
      )
    end
  end
end