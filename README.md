# 料理記録アルバム（プロトタイプ）

「たのしいレシピ」の利用者が、これまでに投稿した料理記録を **一覧（アルバム）で振り返り、種別で絞り込める** ようにする機能のプロトタイプです。

外部APIから記録を取得し、写真を主役にしたグリッドで表示します。

![アルバム画面](docs/screenshot.png)

- 設計の検討観点・意図は **[docs/DESIGN.md](docs/DESIGN.md)** にまとめています。
- AI（Claude Code）の活用方法は DESIGN.md の「AIの活用」および同梱の **[CLAUDE.md](CLAUDE.md)** を参照してください。

---

## 動作環境

- Ruby 3.3.8（`.ruby-version` で固定）
- Rails 8.1
- データベースは **使いません**（全データは外部APIから取得）

そのため起動に DB のセットアップ・マイグレーションは不要です。

---

## 起動方法

お好みで **A. ローカル** または **B. Docker** のどちらでも起動できます。

### A. ローカルで起動

```bash
bundle install
bin/rails server
```

ブラウザで <http://localhost:3000> を開いてください。

> Ruby のバージョンは `.ruby-version`（3.3.8）に合わせてください（rbenv 等）。

### B. Docker で起動

ローカルに Ruby が無くても起動できます。

```bash
docker compose up --build
```

ブラウザで <http://localhost:3000> を開いてください。停止は `docker compose down`。

---

## テスト

RSpec で記述しています。外部APIは WebMock でスタブするため、**ネットワーク接続なし** で実行できます。

```bash
bundle exec rspec
```

---

## 環境変数（任意）

通常は設定不要です。モックサーバー等に向けたい場合のみ指定します。

| 変数 | デフォルト | 説明 |
| --- | --- | --- |
| `COOKING_RECORDS_API_URL` | `https://cooking-records.ex.oishi-kenko.com` | 記録取得APIのベースURL |
| `COOKING_RECORDS_API_OPEN_TIMEOUT` | `3` | 接続タイムアウト（秒） |
| `COOKING_RECORDS_API_READ_TIMEOUT` | `5` | 読み込みタイムアウト（秒） |

例：

```bash
COOKING_RECORDS_API_URL=http://localhost:4000 bin/rails server
```

---

## 主なディレクトリ構成

```
app/
├── clients/
│   └── cooking_records_client.rb   # 外部APIとのHTTP通信（transport層）
├── models/
│   ├── recipe_type.rb              # 種別（主菜/副菜/スープ）の値オブジェクト
│   ├── cooking_record.rb           # 記録1件の値オブジェクト
│   └── cooking_record_album.rb     # 絞り込み＋ページングのドメインロジック
├── controllers/
│   └── cooking_records_controller.rb
├── helpers/
│   └── cooking_records_helper.rb   # フィルタタブ描画など
└── views/cooking_records/          # グリッド・カード・Turbo Stream
spec/                               # RSpec（client / models / requests）
```

レイヤーごとの責務と設計判断は [docs/DESIGN.md](docs/DESIGN.md) を参照してください。
