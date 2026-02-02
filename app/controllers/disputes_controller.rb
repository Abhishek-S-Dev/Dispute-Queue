# app/controllers/disputes_controller.rb
class DisputesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_dispute, only: [:show, :transition]

  def index
    @disputes = Dispute.all
    authorize @disputes
  end

  def show
    authorize @dispute
  end

  def transition
    authorize @dispute, :transition?

    @dispute.transition_to!(
      params[:new_status],
      actor: current_user.email,
      note: params[:note]
    )

    redirect_to @dispute, notice: "Dispute updated."
  end

  private

  def set_dispute
    @dispute = Dispute.find(params[:id])
  end
end