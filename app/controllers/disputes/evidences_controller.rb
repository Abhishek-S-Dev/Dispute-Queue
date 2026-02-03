# frozen_string_literal: true

module Disputes
  class EvidencesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_dispute
    before_action :set_evidence, only: [:destroy]

    def destroy
      authorize @evidence

      @evidence.destroy!
      @dispute.case_actions.create!(
        actor: current_user.email,
        action: "evidence_removed",
        note: "Evidence removed (#{@evidence.kind})",
        details: { evidence_id: @evidence.id, metadata: @evidence.metadata }
      )

      redirect_to @dispute, notice: "Evidence removed."
    end

    private

    def set_dispute
      @dispute = Dispute.find(params[:dispute_id])
      authorize @dispute, :show?
    end

    def set_evidence
      @evidence = @dispute.evidences.find(params[:id])
    end
  end
end
