# CLAUDE.md

## Project Overview

Grok（xAI）APIを利用したX（Twitter）ポスト検索CLIツール。

## Technology Stack

| 項目 | 技術 |
|------|------|
| 言語 | Ruby 4.0.1（mise管理） |
| API | xAI Responses API (`POST https://api.x.ai/v1/responses`) |
| モデル | `grok-4-1-fast` |
| HTTP | `net/http`（標準ライブラリ） |
| テスト | RSpec + WebMock |
| Linter | RuboCop |

## Development Commands

```bash
# 依存gemインストール
mise exec -- bundle install

# RuboCop
mise exec -- bundle exec rubocop

# RSpec
mise exec -- bundle exec rspec

# 実行（オプション詳細は README.md 参照）
mise exec -- ruby xsearch.rb "検索クエリ"
mise exec -- ruby xsearch.rb -u @username -i -v "検索クエリ"
```

## Environment Variables

| 変数名 | 説明 | 設定場所 |
|--------|------|----------|
| `XAI_API_KEY` | xAI APIキー | `mise.local.toml` |

## Architecture

- `XSearch::Client` - xAI Responses APIとの通信を担当
- `XSearch::CLI` - CLI引数パースとメイン処理

## Coding Conventions

- RuboCop設定に従う（`.rubocop.yml`）
- ダブルクォート統一
- publicメソッドにYARDコメント
