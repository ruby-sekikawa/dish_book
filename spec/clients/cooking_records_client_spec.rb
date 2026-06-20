require "rails_helper"

RSpec.describe CookingRecordsClient do
  subject(:client) { described_class.new }

  describe "#fetch" do
    it "requests the given offset/limit and returns the parsed body" do
      stub_records(offset: 10, limit: 5, total: 100, records: [api_record(index: 1)])

      result = client.fetch(offset: 10, limit: 5)

      expect(result.dig("pagination", "total")).to eq(100)
      expect(result["cooking_records"].size).to eq(1)
    end

    it "raises a wrapped error on a non-2xx response" do
      stub_request(:get, "#{ApiStubs::API_BASE}/cooking_records")
        .with(query: hash_including({}))
        .to_return(status: 500, body: "boom")

      expect { client.fetch(offset: 0, limit: 10) }
        .to raise_error(CookingRecordsClient::Error, /500/)
    end

    it "raises a wrapped error on invalid JSON" do
      stub_request(:get, "#{ApiStubs::API_BASE}/cooking_records")
        .with(query: hash_including({}))
        .to_return(status: 200, body: "<html>not json</html>")

      expect { client.fetch(offset: 0, limit: 10) }
        .to raise_error(CookingRecordsClient::Error, /invalid JSON/)
    end

    it "raises a wrapped error on a connection failure" do
      stub_request(:get, "#{ApiStubs::API_BASE}/cooking_records")
        .with(query: hash_including({}))
        .to_timeout

      expect { client.fetch(offset: 0, limit: 10) }
        .to raise_error(CookingRecordsClient::Error, /Could not reach/)
    end
  end
end
