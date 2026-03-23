class HealthController < ApplicationController
  def show
    raise "Database unavailable" unless ActiveRecord::Base.connection.active?
    render json: { status: "ok" }, status: :ok
  rescue StandardError => e
    logger.error("event=health_check_failed reason=\"#{e.message}\"")
    render json: { status: "error", error: "Database connection failed" }, status: :service_unavailable
  end
end
