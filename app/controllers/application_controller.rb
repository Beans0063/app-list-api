class ApplicationController < ActionController::API
  rescue_from StandardError, with: :internal_server_error
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  # Public so the routes.rb can call directly
  def not_found
    render json: { error: "Not found" }, status: :not_found
  end

  private

  def record_not_found
    logger.warn("event=record_not_found resource=app id=#{params[:id]} request_id=#{request.request_id} path=#{request.path}")
    render json: { error: "App not found" }, status: :not_found
  end

  def internal_server_error(exception)
    logger.error("event=internal_server_error exception=#{exception.class} " \
                 "message=\"#{exception.message}\" request_id=#{request.request_id} " \
                 "path=#{request.path}")
    logger.error(exception.backtrace.first(10).join("\n"))
    render json: { error: "Internal server error" }, status: :internal_server_error
  end
end
