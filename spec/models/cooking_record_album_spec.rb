require "rails_helper"

RSpec.describe CookingRecordAlbum do
  subject(:album) { described_class.new }

  # `records` を PAGE_SIZE 単位のページに分け、必要なAPIページをすべてスタブする。
  def stub_full_dataset(records)
    total = records.size
    offset = 0
    while offset < total
      stub_records(
        offset: offset,
        limit: described_class::PAGE_SIZE,
        total: total,
        records: records[offset, described_class::PAGE_SIZE]
      )
      offset += described_class::PAGE_SIZE
    end
  end

  describe "#page without a filter" do
    it "delegates to the API's own offset/limit pagination" do
      records = Array.new(12) { |i| api_record(index: i) }
      stub_records(offset: 0, limit: 12, total: 47, records: records)

      page = album.page

      expect(page.records.size).to eq(12)
      expect(page.total).to eq(47)
      expect(page.more?).to be(true)
      expect(page.next_offset).to eq(12)
    end

    it "reports more? == false on the last page" do
      records = Array.new(11) { |i| api_record(index: i) }
      stub_records(offset: 36, limit: 12, total: 47, records: records)

      page = album.page(offset: 36)

      expect(page.more?).to be(false)
    end
  end

  describe "#page with a category filter" do
    let(:dataset) do
      # スープ5件・主菜42件 — 合計47件をAPIの複数ページにまたがって配置する。
      Array.new(47) { |i| api_record(index: i, recipe_type: i < 5 ? "soup" : "main_dish") }
    end

    before { stub_full_dataset(dataset) }

    it "filters across the full set, since the API has no category param" do
      page = album.page(recipe_type: "soup")

      expect(page.records.map(&:recipe_type).uniq).to eq(["soup"])
      expect(page.total).to eq(5)
      expect(page.more?).to be(false)
    end

    it "paginates the filtered set in memory" do
      page = album.page(recipe_type: "soup", offset: 0, limit: 2)

      expect(page.records.size).to eq(2)
      expect(page.total).to eq(5)
      expect(page.more?).to be(true)
      expect(page.next_offset).to eq(2)
    end
  end

  describe "#page parameter handling" do
    it "treats an unknown recipe_type as no filter" do
      stub_records(offset: 0, limit: 12, total: 47, records: [api_record(index: 1)])

      page = album.page(recipe_type: "dessert")

      expect(page.recipe_type_key).to be_nil
    end

    it "coerces a negative or non-numeric offset to 0" do
      stub_records(offset: 0, limit: 12, total: 47, records: [api_record(index: 1)])

      expect(album.page(offset: "-5").offset).to eq(0)
      expect(album.page(offset: "junk").offset).to eq(0)
    end
  end
end
