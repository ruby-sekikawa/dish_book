require "net/http"
require "json"

# 外部「料理記録」APIのための薄いHTTPクライアント。
#
# 責務はトランスポート（通信）のみ。リクエストの組み立て・タイムアウトの適用・
# JSONボディの素のHash化（または独自エラーの送出）を行う。ページング戦略・
# 絞り込み・ビューについては一切関知せず、それらは CookingRecordAlbum が担う。
# ネットワーク境界をここだけに閉じ込めることで、このオブジェクト1つをスタブ
# すればアプリの他の部分を単体テストできる。
class CookingRecordsClient
  # API通信で起きたあらゆる失敗（接続失敗・タイムアウト・非2xx・不正なJSON）に
  # 対して送出する。呼び出し側は Net::HTTP が投げる多数の低レベル例外ではなく、
  # この1種類だけを捕捉すればよい。
  class Error < StandardError; end

  RECORDS_PATH = "/cooking_records".freeze

  def initialize(config = Rails.application.config.x.cooking_records_api)
    @base_url = config.base_url
    @open_timeout = config.open_timeout
    @read_timeout = config.read_timeout
  end

  # 記録を1ページ分取得する。
  # パース済みのレスポンスHashを返す: { "pagination" => {...}, "cooking_records" => [...] }
  def fetch(offset:, limit:)
    uri = URI.join(@base_url, RECORDS_PATH)
    uri.query = URI.encode_www_form(offset: offset, limit: limit)
    get(uri)
  end

  private

  def get(uri)
    response = Net::HTTP.start(
      uri.host, uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: @open_timeout,
      read_timeout: @read_timeout
    ) { |http| http.get(uri.request_uri) }

    unless response.is_a?(Net::HTTPSuccess)
      raise Error, "Cooking Records API responded with #{response.code}"
    end

    JSON.parse(response.body)
  rescue JSON::ParserError => e
    raise Error, "Cooking Records API returned invalid JSON: #{e.message}"
  rescue Error
    raise
  rescue StandardError => e
    # Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED など
    raise Error, "Could not reach Cooking Records API: #{e.class}: #{e.message}"
  end
end
