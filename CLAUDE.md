# CLAUDE.md

このリポジトリで AI コーディング（Claude Code 等）を使う際に前提とすべき方針。

## プロジェクト概要
「料理記録アルバム」プロトタイプ。外部APIから取得した料理記録を、写真主役のグリッドで一覧表示し、種別で絞り込める Rails アプリ。詳細は `docs/DESIGN.md`。

## 重要な前提
- **データベースを使わない**（`--skip-active-record`）。永続化すべき自前データはなく、全データは外部APIから取得する。ActiveRecord 前提のコードを足さないこと。
- 外部APIは `https://cooking-records.ex.oishi-kenko.com/cooking_records`。ベースURLは `COOKING_RECORDS_API_URL` で差し替え可能。
- APIに **種別フィルタのパラメータは無い**。絞り込みはアプリ側で行う（`CookingRecordAlbum` 参照）。

## レイヤーと責務（崩さない）
- `app/clients/cooking_records_client.rb` … HTTP通信のみ。失敗は `CookingRecordsClient::Error` に正規化。
- `app/models/cooking_record_album.rb` … 絞り込み＋ページングのドメインロジック（戦略の所有者）。
- `app/models/cooking_record.rb` / `recipe_type.rb` … 値オブジェクト。表示用の正規化はここに置く。
- コントローラは薄く。判断はドメインへ委譲し、HTML / Turbo Stream の出し分けに専念。

## UI
- Hotwire (Turbo)。「もっと見る」は Turbo Stream による追記。素の CSS（ビルド工程なし）。

## テスト
- RSpec。外部APIは WebMock でスタブし、ネットワーク非依存に保つ（`spec/support/api_stubs.rb` のヘルパを使う）。
- 実行：`bundle exec rspec`

## 環境
- Ruby 3.3.8（`.ruby-version`）。Ruby 3.3.0 は Rails 8.1 とパーサ非互換のため使わない。
- 起動はローカル（`bin/rails s`）と Docker（`docker compose up`）の両対応を維持する。
