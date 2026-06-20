# 外部「料理記録」APIの設定。
#
# ベースURLは環境変数から読み込む。これにより、レビュアーがコードを変更せずに
# モック/ステージングサーバーへ向け先を切り替えられる。未設定の場合は課題で
# 指定された本番エンドポイントにフォールバックする。
Rails.application.config.x.cooking_records_api = ActiveSupport::OrderedOptions.new
Rails.application.config.x.cooking_records_api.base_url =
  ENV.fetch("COOKING_RECORDS_API_URL", "https://cooking-records.ex.oishi-kenko.com")
Rails.application.config.x.cooking_records_api.open_timeout =
  Integer(ENV.fetch("COOKING_RECORDS_API_OPEN_TIMEOUT", 3))
Rails.application.config.x.cooking_records_api.read_timeout =
  Integer(ENV.fetch("COOKING_RECORDS_API_READ_TIMEOUT", 5))
