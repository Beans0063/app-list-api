require "rails_helper"

RSpec.describe "Apps API", type: :request do
  describe "GET /v1/apps" do
    let!(:picnic_basket) { create(:app, name: "Picnic Basket", tagline: "The best way to fill up your picnic basket!") }
    let!(:sandwich_builder) { create(:app, name: "Sandwich Builder", tagline: "Design the tastiest sandwiches") }

    it "returns all apps with a paginated envelope" do
      get "/v1/apps"

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/json")
      json = JSON.parse(response.body)
      expect(json["apps"].length).to eq(2)
      expect(json["meta"]).to include("page" => 1, "per_page" => 20, "total" => 2)
    end

    it "returns the correct fields for each app" do
      get "/v1/apps"

      json = JSON.parse(response.body)
      app = json["apps"].first
      expect(app.keys).to contain_exactly("id", "name", "tagline", "image_url")
    end

    it "returns apps in alphabetical order by name" do
      get "/v1/apps"

      json = JSON.parse(response.body)
      names = json["apps"].map { |a| a["name"] }
      expect(names).to eq(names.sort)
    end

    context "with a search query" do
      it "returns apps matching the name" do
        get "/v1/apps", params: { q: "Picnic" }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(1)
        expect(json["apps"].first["name"]).to eq("Picnic Basket")
      end

      it "returns apps matching the tagline" do
        get "/v1/apps", params: { q: "tastiest" }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(1)
        expect(json["apps"].first["name"]).to eq("Sandwich Builder")
      end

      it "is case-insensitive" do
        get "/v1/apps", params: { q: "picnic" }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(1)
      end

      it "returns an empty array when no apps match" do
        get "/v1/apps", params: { q: "xyz_no_match" }

        json = JSON.parse(response.body)
        expect(json["apps"]).to eq([])
        expect(json["meta"]["total"]).to eq(0)
      end

      it "returns all apps when the query is blank" do
        get "/v1/apps", params: { q: "" }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(2)
      end
    end

    context "with invalid parameters" do
      it "returns 400 when q is an array" do
        get "/v1/apps", params: { "q[]" => "foo" }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Invalid parameter: q")
      end

      it "returns 400 when page is an array" do
        get "/v1/apps", params: { "page[]" => "1" }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to eq("Invalid parameter: page")
      end

      it "returns 400 when the search query exceeds the max length" do
        get "/v1/apps", params: { q: "a" * 101 }

        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json["error"]).to include("Search query too long")
      end
    end

    context "with pagination" do
      before do
        create_list(:app, 3)  # 5 total with the two from let!
      end

      it "respects per_page" do
        get "/v1/apps", params: { per_page: 2 }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(2)
        expect(json["meta"]).to include("page" => 1, "per_page" => 2, "total" => 5)
      end

      it "respects page" do
        get "/v1/apps", params: { per_page: 2, page: 3 }

        json = JSON.parse(response.body)
        expect(json["apps"].length).to eq(1)
        expect(json["meta"]["page"]).to eq(3)
      end

      it "returns an empty array for a page past the end" do
        get "/v1/apps", params: { per_page: 2, page: 100 }

        json = JSON.parse(response.body)
        expect(json["apps"]).to eq([])
        expect(json["meta"]["total"]).to eq(5)
      end

      it "clamps per_page to the maximum" do
        get "/v1/apps", params: { per_page: 999 }

        json = JSON.parse(response.body)
        expect(json["meta"]["per_page"]).to eq(100)
      end

      it "treats negative page as page 1" do
        get "/v1/apps", params: { page: -5 }

        json = JSON.parse(response.body)
        expect(json["meta"]["page"]).to eq(1)
      end
    end
  end

  describe "GET /v1/apps/:id" do
    let!(:record) { create(:app, name: "Picnic Basket", tagline: "The best way to fill up your picnic basket!") }

    it "returns the app" do
      get "/v1/apps/#{record.id}"

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/json")
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(record.id)
      expect(json["name"]).to eq("Picnic Basket")
      expect(json["tagline"]).to eq("The best way to fill up your picnic basket!")
      expect(json["image_url"]).to eq(record.image_url)
    end

    it "returns 404 with an error message for a missing app" do
      get "/v1/apps/999999"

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
      expect(json["error"]).to eq("Not found")
    end

    it "returns 404 as JSON for the root path" do
      get "/"

      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Not found")
    end
  end

  describe "error handling" do
    it "returns 500 as JSON when an unexpected error occurs" do
      allow(App).to receive(:find).and_raise(StandardError, "something went wrong")

      get "/v1/apps/1"

      expect(response).to have_http_status(:internal_server_error)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Internal server error")
    end
  end
end
