module V1
  class AppsController < ApplicationController
    DEFAULT_PAGE = 1
    DEFAULT_PER_PAGE = 20
    MAX_PER_PAGE = 100
    MAX_SEARCH_LENGTH = 100

    before_action :validate_params

    def index
      apps = params[:q].present? ? App.search(params[:q]) : App.all
      apps = apps.order(:name)

      total = apps.count
      paginated = apps.offset(offset).limit(per_page)

      if params[:q].present?
        logger.info("event=search query=\"#{params[:q]}\" results=#{total} page=#{page} request_id=#{request.request_id}")
      end

      render json: {
        apps: AppSerializer.render_as_hash(paginated),
        meta: {
          page: page,
          per_page: per_page,
          total: total
        }
      }
    end

    def show
      app = App.find(params[:id])
      render json: AppSerializer.render(app)
    end

    private

    def validate_params
      %i[q page per_page].each do |key|
        if params[key].present? && !params[key].is_a?(String)
          logger.warn("event=invalid_param param=#{key} reason=not_a_string request_id=#{request.request_id} ip=#{request.remote_ip}")
          return render json: { error: "Invalid parameter: #{key}" }, status: :bad_request
        end
      end

      if params[:q].present? && params[:q].length > MAX_SEARCH_LENGTH
        logger.warn("event=invalid_param param=q reason=too_long length=#{params[:q].length} request_id=#{request.request_id} ip=#{request.remote_ip}")
        render json: { error: "Search query too long (max #{MAX_SEARCH_LENGTH} characters)" }, status: :bad_request
      end
    end

    def page
      @page ||= [ (params[:page] || DEFAULT_PAGE).to_i, 1 ].max
    end

    def per_page
      @per_page ||= (params[:per_page] || DEFAULT_PER_PAGE).to_i.clamp(1, MAX_PER_PAGE)
    end

    def offset
      (page - 1) * per_page
    end
  end
end
