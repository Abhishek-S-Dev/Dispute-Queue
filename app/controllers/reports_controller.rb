class ReportsController < ApplicationController
  before_action :authenticate_user!

  def daily_dispute_volume
    from = params[:from]&.to_date || 30.days.ago.to_date
    to   = params[:to]&.to_date || Date.today
    tz   = current_user.time_zone

    data = Dispute
      .where(opened_at: from.beginning_of_day..to.end_of_day)
      .group("DATE(opened_at AT TIME ZONE 'UTC' AT TIME ZONE ?)", tz)
      .select(
        "DATE(opened_at AT TIME ZONE 'UTC' AT TIME ZONE '#{tz}') AS day,
         COUNT(*) AS dispute_count,
         SUM(amount_cents) AS total_amount_cents"
      )
      .order("day ASC")

    respond_to do |format|
      format.html { @rows = data }
      format.json do
        render json: data.map { |row|
          {
            day: row.day,
            dispute_count: row.dispute_count,
            total_amount_cents: row.total_amount_cents
          }
        }
      end
    end
  end
end