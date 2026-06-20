# APIが返す3つの料理種別のいずれか1つを表す値オブジェクト。
#
# 既知のキー・日本語ラベル・表示順をここに集約することで、コントローラやビューから
# マジックストリングを排除し、フィルタUIに単一の真実（Single Source of Truth）を
# 与える。
class RecipeType
  # 表示順で宣言する。この順序がそのままフィルタタブの並び順になる。
  ATTRIBUTES = [
    { key: "main_dish", label: "主菜・主食" },
    { key: "side_dish", label: "副菜" },
    { key: "soup",      label: "スープ" }
  ].freeze

  attr_reader :key, :label

  def initialize(key:, label:)
    @key = key
    @label = label
  end

  class << self
    def all
      @all ||= ATTRIBUTES.map { |attrs| new(**attrs) }
    end

    def keys
      @keys ||= ATTRIBUTES.map { |attrs| attrs[:key] }
    end

    # キーから種別を引く。未知・空のキーは nil を返し、呼び出し側が例外ではなく
    # 「絞り込みなし」として扱えるようにする。
    def find(key)
      return nil if key.blank?

      all.find { |type| type.key == key.to_s }
    end

    def valid?(key)
      keys.include?(key.to_s)
    end

    # キーに対応する表示用ラベルを返す。APIが未知の種別を返した場合は、生のキーを
    # そのままフォールバックとして返す。
    def label_for(key)
      find(key)&.label || key.to_s
    end
  end
end
