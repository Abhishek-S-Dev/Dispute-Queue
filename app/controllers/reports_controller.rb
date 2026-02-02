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

  def time_to_decision
    tz = current_user.time_zone
    from = params[:from]&.to_date || 30.days.ago.to_date
    to   = params[:to]&.to_date || Date.today

    disputes = Dispute.where(status: %i[won lost])
                      .where(closed_at: from.beginning_of_day..to.end_of_day)

    durations = disputes.map do |d|
      next unless d.opened_at && d.closed_at
      (d.closed_at.in_time_zone(tz) - d.opened_at.in_time_zone(tz)).to_f
    end.compact.sort

    return render json: { error: "No closed disputes found" }, status: :not_found if durations.empty?

    render json: {
      from: from,
      to: to,
      total_disputes: durations.size,
      p50_seconds: percentile(durations, 50),
      p90_seconds: percentile(durations, 90)
    }
  end

  private

  def percentile(array, percentile)
    return nil if array.empty?
    k = (percentile.to_f / 100) * (array.size - 1)
    f = k.floor
    c = k.ceil
    return array[f] if f == c
    array[f] + (k - f) * (array[c] - array[f])
  end
end