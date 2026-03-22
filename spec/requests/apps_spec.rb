require "rails_helper"

RSpec.describe "Apps API", type: :request do
  describe "GET /apps" do
    let!(:picnic_basket) { create(:app, name: "Picnic Basket", tagline: "The best way to fill up your picnic basket!") }
    let!(:sandwich_builder) { create(:app, name: "Sandwich Builder", tagline: "Design the tastiest sandwiches") }

    it "returns all apps" do
      get "/apps"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns the correct fields for each app" do
      get "/apps"

      json = JSON.parse(response.body)
      app = json.first
      expect(app.keys).to contain_exactly("id", "name", "tagline", "image_url")
    end

    context "with a search query" do
      it "returns apps matching the name" do
        get "/apps", params: { q: "Picnic" }

        json = JSON.parse(response.body)
        expect(json.length).to eq(1)
        expect(json.first["name"]).to eq("Picnic Basket")
      end

      it "returns apps matching the tagline" do
        get "/apps", params: { q: "tastiest" }

        json = JSON.parse(response.body)
        expect(json.length).to eq(1)
        expect(json.first["name"]).to eq("Sandwich Builder")
      end

      it "is case-insensitive" do
        get "/apps", params: { q: "picnic" }

        json = JSON.parse(response.body)
        expect(json.length).to eq(1)
      end

      it "returns an empty array when no apps match" do
        get "/apps", params: { q: "xyz_no_match" }

        json = JSON.parse(response.body)
        expect(json).to eq([])
      end
    end
  end

  describe "GET /apps/:id" do
    let!(:record) { create(:app, name: "Picnic Basket", tagline: "The best way to fill up your picnic basket!") }

    it "returns the app" do
      get "/apps/#{record.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(record.id)
      expect(json["name"]).to eq("Picnic Basket")
      expect(json["tagline"]).to eq("The best way to fill up your picnic basket!")
      expect(json["image_url"]).to eq(record.image_url)
    end

    it "returns 404 with an error message for a missing app" do
      get "/apps/999999"

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("App not found")
    end
  end

  describe "unmatched routes" do
    it "returns 404 as JSON for an unknown path" do
      get "/unknown/path"

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("App not found")
    end
  end

  describe "error handling" do
    it "returns 500 as JSON when an unexpected error occurs" do
      allow(App).to receive(:find).and_raise(StandardError, "something went wrong")

      get "/apps/1"

      expect(response).to have_http_status(:internal_server_error)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Internal server error")
    end
  end
end
