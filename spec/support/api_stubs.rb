# spec 内で外部「料理記録」APIをスタブするためのヘルパ。これにより、テストを
# 決定的にし、ネットワークへ一切アクセスしないようにする。
module ApiStubs
  API_BASE = Rails.application.config.x.cooking_records_api.base_url

  # ダミーのAPI記録を生成する。`index` によって日時を降順に保ち、実APIの並び順を
  # 模倣する。
  def api_record(index:, recipe_type: "main_dish")
    {
      "image_url" => "#{API_BASE}/images/#{index}.jpg",
      "comment" => "コメント#{index}",
      "recipe_type" => recipe_type,
      "recorded_at" => format("2018-05-%02d 12:00:00", 30 - index)
    }
  end

  # GET /cooking_records?offset=&limit= の呼び出し1回分を、固定のページ内容で
  # スタブする。
  def stub_records(offset:, limit:, total:, records:)
    body = {
      "pagination" => { "total" => total, "offset" => offset, "limit" => limit },
      "cooking_records" => records
    }
    stub_request(:get, "#{API_BASE}/cooking_records")
      .with(query: { offset: offset.to_s, limit: limit.to_s })
      .to_return(
        status: 200,
        body: body.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end
end
