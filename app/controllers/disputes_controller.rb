class DisputesController < ApplicationController
  before_action :authenticate_user!

  def index
    @disputes = Dispute
      .includes(:charge)
      .order(created_at: :desc)
  end

  def show
    @dispute = Dispute
      .includes(:charge, :case_actions, :evidences)
      .find(params[:id])
  end
end