class ApplicationController < ActionController::API
  rescue_from StandardError, with: :internal_server_error
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  # Public so the catch-all route can dispatch to it directly
  def not_found
    render json: { error: "App not found" }, status: :not_found
  end

  private

  def internal_server_error(exception)
    logger.error("#{exception.class}: #{exception.message}\n#{exception.backtrace.first(10).join("\n")}")
    render json: { error: "Internal server error" }, status: :internal_server_error
  end
end
