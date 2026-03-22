require "rails_helper"

RSpec.describe "Health check", type: :request do
  describe "GET /up" do
    it "returns ok when the database is connected" do
      get "/up"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("ok")
    end

    it "returns 503 when the database is unavailable" do
      allow(ActiveRecord::Base).to receive(:connection).and_raise(StandardError, "connection refused")

      get "/up"

      expect(response).to have_http_status(:service_unavailable)
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["error"]).to eq("Database connection failed")
    end
  end
end
