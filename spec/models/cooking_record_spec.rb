require "rails_helper"

RSpec.describe CookingRecord do
  let(:attrs) do
    {
      "image_url" => "https://example.com/1.jpg",
      "comment" => "おいしくできました",
      "recipe_type" => "main_dish",
      "recorded_at" => "2018-04-21 14:04:22"
    }
  end

  describe ".from_api" do
    it "maps every field, parsing the timestamp" do
      record = described_class.from_api(attrs)

      expect(record.image_url).to eq("https://example.com/1.jpg")
      expect(record.comment).to eq("おいしくできました")
      expect(record.recipe_type).to eq("main_dish")
      expect(record.recorded_at).to eq(Time.utc(2018, 4, 21, 14, 4, 22))
    end
  end

  describe "#recipe_type_label" do
    it "uses the Japanese label" do
      expect(described_class.from_api(attrs).recipe_type_label).to eq("主菜・主食")
    end
  end

  describe "#recorded_on_text" do
    it "formats the date in Japanese" do
      expect(described_class.from_api(attrs).recorded_on_text).to eq("2018年4月21日")
    end

    it "is nil when the timestamp is missing" do
      record = described_class.from_api(attrs.merge("recorded_at" => nil))
      expect(record.recorded_on_text).to be_nil
    end
  end
end
