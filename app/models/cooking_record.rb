# APIが返す料理記録1件を表す、不変の値オブジェクト。データベースのテーブルとは結びつかず、
# APIから受け取ったHashを、アプリ内で扱いやすい・ビューで表示しやすい形に整えるためのクラス
#
# .from_api で生のAPI Hash から生成し、ビューが必要とするデータ（パース済みの
# 日時、表示用の種別ラベルなど）を正規化する。これによりテンプレートを宣言的に
# 保てる。
class CookingRecord
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :image_url, :string
  attribute :comment, :string
  attribute :recipe_type, :string
  attribute :recorded_at, :datetime

  # APIの "cooking_records" 配列の1要素から記録を生成する。
  def self.from_api(attrs)
    new(
      image_url: attrs["image_url"],
      comment: attrs["comment"],
      recipe_type: attrs["recipe_type"],
      recorded_at: attrs["recorded_at"]
    )
  end

  # 各カードに表示するバッジ用の日本語ラベル。
  def recipe_type_label
    RecipeType.label_for(recipe_type)
  end

  # 各写真の下に表示する日付（例: "2018年5月1日"）。日時が欠落していても、
  # 1件の不正な記録でグリッド全体が壊れないようガードする。
  def recorded_on_text
    recorded_at&.strftime("%Y年%-m月%-d日")
  end
end
