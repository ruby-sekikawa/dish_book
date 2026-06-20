# 生のAPIを、アルバム画面が必要とする「ページング済み・任意で絞り込み済み」の
# フィードに変換するドメインサービス。ページングの「戦略」をこのクラスが所有する
# ことで、コントローラは薄い調整役のまま、クライアントは純粋な通信担当のままに
# 保てる。
#
# 種別フィルタが有効かどうかで、2つの戦略を切り替える:
#
#   * 絞り込みなし（通常ケース） -> APIが持つ offset/limit ページングへそのまま
#     委譲する。効率的で、データ量が増えてもスケールする。
#
#   * 絞り込みあり -> APIには種別パラメータが無いため、全件を一度取得して
#     メモリ上で絞り込み・ページングする。1ユーザーあたり平均約50件（課題記載）
#     という前提なので許容できる。本番化時のトレードオフは README / 設計資料に
#     記載している。
class CookingRecordAlbum
  PAGE_SIZE = 12

  # 1回のページ取得結果を表す不変オブジェクト。`more?` はビューに「もっと見る」
  # ボタンを表示すべきかを伝え、`next_offset` は次ページの開始位置を表す。
  Page = Struct.new(:records, :total, :offset, :limit, :recipe_type_key, keyword_init: true) do
    def more?
      offset + records.size < total
    end

    def next_offset
      offset + limit
    end

    def empty?
      records.empty?
    end
  end

  def initialize(client: CookingRecordsClient.new)
    @client = client
  end

  def page(recipe_type: nil, offset: 0, limit: PAGE_SIZE)
    offset = normalize(offset, 0)
    limit  = normalize(limit, PAGE_SIZE)
    key    = RecipeType.valid?(recipe_type) ? recipe_type.to_s : nil

    key ? filtered_page(key, offset, limit) : unfiltered_page(offset, limit)
  end

  private

  def unfiltered_page(offset, limit)
    response = @client.fetch(offset: offset, limit: limit)
    records  = build_records(response["cooking_records"])
    total    = response.dig("pagination", "total") || records.size

    Page.new(records: records, total: total, offset: offset, limit: limit, recipe_type_key: nil)
  end

  def filtered_page(key, offset, limit)
    matching = fetch_all.select { |record| record.recipe_type == key }

    Page.new(
      records: matching.slice(offset, limit) || [],
      total: matching.size,
      offset: offset,
      limit: limit,
      recipe_type_key: key
    )
  end

  # 全件を集め終わるまでAPIを1ページずつ辿る。APIが報告する `total` を上限とし、
  # 空バッチのガードを設けることで、不正な挙動のAPIでも無限ループしないようにする。
  def fetch_all
    first   = @client.fetch(offset: 0, limit: PAGE_SIZE)
    total   = first.dig("pagination", "total").to_i
    records = build_records(first["cooking_records"])

    while records.size < total
      batch = build_records(@client.fetch(offset: records.size, limit: PAGE_SIZE)["cooking_records"])
      break if batch.empty?

      records.concat(batch)
    end

    records
  end

  def build_records(raw)
    Array(raw).map { |attrs| CookingRecord.from_api(attrs) }
  end

  # ユーザー入力のパラメータを、妥当な非負整数に変換する。
  def normalize(value, default)
    n = Integer(value)
    n.negative? ? default : n
  rescue ArgumentError, TypeError
    default
  end
end
