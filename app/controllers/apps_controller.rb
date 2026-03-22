class AppsController < ApplicationController
  def index
    apps = if params[:q].present?
      App.search(params[:q])
    else
      App.all
    end

    render json: AppSerializer.render(apps)
  end

  def show
    app = App.find(params[:id])
    render json: AppSerializer.render(app)
  end
end
