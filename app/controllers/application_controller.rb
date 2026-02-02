class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  include Pundit::Authorization

  before_action :authenticate_user!
  around_action :set_time_zone

  private

  def set_time_zone(&block)
    Time.use_zone(current_user&.time_zone || "UTC", &block)
  end
end
