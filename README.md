# xsearch

Grok（xAI）APIを利用したX（Twitter）ポスト検索CLIツール。

## Setup

```bash
# 依存gemインストール
mise exec -- bundle install

# APIキー設定（mise.local.tomlを作成）
cat > mise.local.toml << 'EOF'
[env]
XAI_API_KEY = "xai-YOUR_API_KEY"
EOF
```

APIキーは [console.x.ai](https://console.x.ai) で取得。

## Usage

```bash
# キーワード検索
mise exec -- ruby xsearch.rb "Ruby on Rails 最新情報"

# ユーザー指定検索
mise exec -- ruby xsearch.rb -u @username "検索キーワード"

# 日付範囲指定
mise exec -- ruby xsearch.rb --from 2026-02-01 --to 2026-02-14 "イラスト"

# 画像理解を有効化（イラスト検索向け）
mise exec -- ruby xsearch.rb --images "イラスト 水彩"

# 動画理解を有効化
mise exec -- ruby xsearch.rb --videos "解説動画"

# システムプロンプトを追加（出力形式の指示等）
mise exec -- ruby xsearch.rb -s "時系列でまとめてください" "oni5 御琴"

# 複数オプション組み合わせ
mise exec -- ruby xsearch.rb -u @user1 --from 2026-02-01 --images "イラスト"
```

## Options

| オプション | 短縮 | 説明 |
|-----------|------|------|
| `--user HANDLE` | `-u` | 検索対象ユーザー（複数指定可） |
| `--exclude HANDLE` | `-e` | 除外ユーザー（複数指定可） |
| `--from DATE` | `-f` | 検索開始日（YYYY-MM-DD） |
| `--to DATE` | `-t` | 検索終了日（YYYY-MM-DD） |
| `--images` | `-i` | 画像理解を有効化 |
| `--videos` | `-v` | 動画理解を有効化 |
| `--system-prompt PROMPT` | `-s` | 追加のシステムプロンプト |
| `--model MODEL` | `-m` | 使用モデル（デフォルト: grok-4-1-fast） |
| `--help` | `-h` | ヘルプを表示 |
