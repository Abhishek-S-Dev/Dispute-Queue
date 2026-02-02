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
end