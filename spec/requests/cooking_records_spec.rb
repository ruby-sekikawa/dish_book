require "rails_helper"

RSpec.describe "Cooking records album", type: :request do
  describe "GET / (album)" do
    it "renders the grid of records" do
      records = Array.new(12) { |i| api_record(index: i) }
      stub_records(offset: 0, limit: 12, total: 47, records: records)

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("料理記録アルバム")
      expect(response.body.scan(/class="card"/).size).to eq(12)
      expect(response.body).to include("もっと見る") # 47 > 12 なので続きが残る
    end

    it "shows a friendly message when the API is unavailable" do
      stub_request(:get, "#{ApiStubs::API_BASE}/cooking_records")
        .with(query: hash_including({}))
        .to_return(status: 500, body: "boom")

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("料理記録の取得に失敗しました")
    end
  end

  describe "GET /cooking_records?recipe_type=soup (filter)" do
    it "shows only matching records and marks the tab active" do
      dataset = Array.new(20) { |i| api_record(index: i, recipe_type: i < 3 ? "soup" : "side_dish") }
      stub_records(offset: 0, limit: 12, total: 20, records: dataset[0, 12])
      stub_records(offset: 12, limit: 12, total: 20, records: dataset[12, 8])

      get cooking_records_path(recipe_type: "soup")

      expect(response).to have_http_status(:ok)
      expect(response.body.scan(/class="card"/).size).to eq(3)
      expect(response.body).to include("filter-tab--active")
    end
  end

  describe 'GET "もっと見る" (Turbo Stream)' do
    it "returns turbo-stream actions to append the next page" do
      stub_records(offset: 12, limit: 12, total: 47, records: Array.new(12) { |i| api_record(index: i) })

      get cooking_records_path(offset: 12),
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include('action="append"', 'target="records"')
      expect(response.body).to include('action="replace"', 'target="load_more"')
    end

    it "responds 503 with an error stream when the API fails mid-scroll" do
      stub_request(:get, "#{ApiStubs::API_BASE}/cooking_records")
        .with(query: hash_including({}))
        .to_return(status: 500, body: "boom")

      get cooking_records_path(offset: 12),
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response).to have_http_status(:service_unavailable)
      expect(response.body).to include("料理記録の取得に失敗しました")
    end
  end
end
