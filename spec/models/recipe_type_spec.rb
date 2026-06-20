require "rails_helper"

RSpec.describe RecipeType do
  describe ".keys" do
    it "lists the three known categories in display order" do
      expect(RecipeType.keys).to eq(%w[main_dish side_dish soup])
    end
  end

  describe ".find" do
    it "returns the type for a known key" do
      expect(RecipeType.find("side_dish").label).to eq("副菜")
    end

    it "returns nil for blank or unknown keys" do
      expect(RecipeType.find(nil)).to be_nil
      expect(RecipeType.find("")).to be_nil
      expect(RecipeType.find("dessert")).to be_nil
    end
  end

  describe ".valid?" do
    it "accepts only known keys" do
      expect(RecipeType.valid?("soup")).to be(true)
      expect(RecipeType.valid?("dessert")).to be(false)
      expect(RecipeType.valid?(nil)).to be(false)
    end
  end

  describe ".label_for" do
    it "returns the Japanese label for a known key" do
      expect(RecipeType.label_for("main_dish")).to eq("主菜・主食")
    end

    it "falls back to the raw key for an unknown category" do
      expect(RecipeType.label_for("dessert")).to eq("dessert")
    end
  end
end
