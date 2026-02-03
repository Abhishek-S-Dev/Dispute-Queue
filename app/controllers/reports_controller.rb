class ReportsController < ApplicationController
  before_action :authenticate_user!

  def daily_dispute_volume
    from = params[:from]&.to_date || 30.days.ago.to_date
    to   = params[:to]&.to_date || Date.today
    tz   = current_user.time_zone || "UTC"

    @rows = Dispute
      .where(opened_at: range_start..range_end)
      .select(
        "DATE(opened_at AT TIME ZONE 'UTC' AT TIME ZONE #{ActiveRecord::Base.connection.quote(tz)}) AS day",
        "COUNT(*) AS dispute_count",
        "SUM(amount_cents) AS total_amount_cents"
      )
      .group("DATE(opened_at AT TIME ZONE 'UTC' AT TIME ZONE #{ActiveRecord::Base.connection.quote(tz)})")
      .order("day ASC")

    respond_to do |format|
      format.html
      format.json do
        render json: @rows.map { |r| { day: r.day, dispute_count: r.dispute_count, total_amount_cents: r.total_amount_cents } }
      end
    end
  end

  def time_to_decision
    from = params[:from]&.to_date || 30.days.ago.to_date
    to   = params[:to]&.to_date || Date.current
    tz   = safe_time_zone(current_user.time_zone)

    range_start = time_zone_parse_date(tz, from).beginning_of_day.utc
    range_end   = time_zone_parse_date(tz, to).end_of_day.utc

    disputes = Dispute.where(status: %i[won lost]).where(closed_at: range_start..range_end)

    with_durations = disputes.filter_map do |d|
      next unless d.opened_at && d.closed_at
      closed_in_tz = d.closed_at.in_time_zone(tz)
      secs = (d.closed_at - d.opened_at).to_f
      week_start = closed_in_tz.beginning_of_week(:sunday)
      { week_start: week_start, duration_seconds: secs }
    end

    @weekly = with_durations
      .group_by { |h| h[:week_start] }
      .transform_values do |list|
        durations = list.map { |h| h[:duration_seconds] }.sort
        {
          p50_seconds: percentile(durations, 50),
          p90_seconds: percentile(durations, 90),
          count: durations.size
        }
      end
      .sort_by { |week_start, _| week_start }

    respond_to do |format|
      format.html
      format.json do
        if with_durations.empty?
          return render json: { error: "No closed disputes in range" }, status: :not_found
        end
        render json: {
          from: from,
          to: to,
          time_zone: tz,
          by_week: @weekly.map { |week_start, stats| { week_start: week_start.iso8601, **stats } }
        }
      end
    end
  end

  private

  def safe_time_zone(name)
    return "UTC" if name.blank?
    ActiveSupport::TimeZone[name].present? ? name : "UTC"
  end

  def time_zone_parse_date(tz_name, date)
    zone = ActiveSupport::TimeZone[tz_name] || ActiveSupport::TimeZone["UTC"]
    zone.local(date.year, date.month, date.day)
  end

  def percentile(array, percentile)
    return nil if array.empty?
    k = (percentile.to_f / 100) * (array.size - 1)
    f = k.floor
    c = k.ceil
    return array[f] if f == c
    array[f] + (k - f) * (array[c] - array[f])
  end
end