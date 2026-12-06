# xsearch

CLI tool for searching X (Twitter) posts using the Grok (xAI) API.

## Example

This tool sends your query to the Grok (xAI) API, which searches X posts and returns a summary with source URLs.

```bash
mise exec -- ruby xsearch.rb "OpenAI"
```

Sample output from a live run (December 2026, trimmed for brevity):

```text
=== 検索結果 ===

OpenAIに関するX投稿の検索結果に基づき、以下の事実が確認できました：

- OpenAIは人工知能（AI）研究と展開に注力する研究組織および技術企業で、GPTシリーズ（ChatGPTの基盤）などを開発し、AGIが人類全体に利益をもたらすことを使命としている。[[1]](https://x.com/VampireTweetz/status/1840600165276876926)
- OpenAIはデバイス操作やタスク自動化を行うAIエージェントを開発中である。[[4]](https://x.com/rowancheung/status/1755789379912470704)
- OpenAIとAnthropicは未公開モデルのテストで暗号技術の弱点を共同発表し、耐量子暗号への移行を前倒しする方針を示した（2026年12月時点）。[[5]](https://x.com/kenebeii/status/2129417353897414863)
```

## Setup

```bash
# Install dependencies
mise exec -- bundle install

# Set API key (create mise.local.toml)
cat > mise.local.toml << 'EOF'
[env]
XAI_API_KEY = "xai-YOUR_API_KEY"
EOF
```

Get your API key at [console.x.ai](https://console.x.ai).

## Usage

```bash
# Keyword search
mise exec -- ruby xsearch.rb "Ruby on Rails latest"

# Search by user
mise exec -- ruby xsearch.rb -u @username "search keyword"

# Date range
mise exec -- ruby xsearch.rb --from 2026-02-01 --to 2026-02-14 "illustration"

# Enable image understanding
mise exec -- ruby xsearch.rb --images "illustration watercolor"

# Enable video understanding
mise exec -- ruby xsearch.rb --videos "tutorial video"

# Add custom system prompt (e.g., output format instructions)
mise exec -- ruby xsearch.rb -s "Summarize in chronological order" "search query"

# Combine multiple options
mise exec -- ruby xsearch.rb -u @user1 --from 2026-02-01 --images "illustration"

# Filter-only search (no query needed when filters are specified)
mise exec -- ruby xsearch.rb -u @username
mise exec -- ruby xsearch.rb --from 2026-02-01 --to 2026-02-28
```

## Options

| Option | Short | Description |
|--------|-------|-------------|
| `--user HANDLE` | `-u` | Filter by user (can specify multiple) |
| `--exclude HANDLE` | `-e` | Exclude user (can specify multiple) |
| `--from DATE` | `-f` | Start date (YYYY-MM-DD) |
| `--to DATE` | `-t` | End date (YYYY-MM-DD) |
| `--images` | `-i` | Enable image understanding |
| `--videos` | `-v` | Enable video understanding |
| `--system-prompt PROMPT` | `-s` | Additional system prompt |
| `--model MODEL` | `-m` | Model to use (default: grok-4-1-fast) |
| `--help` | `-h` | Show help |
