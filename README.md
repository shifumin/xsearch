# xsearch

CLI tool for searching X (Twitter) posts using the Grok (xAI) API.

## Example

This tool sends your query to the Grok (xAI) API, which searches X posts and returns a summary with source URLs.

```bash
mise exec -- ruby xsearch.rb -u @username "Ruby"
```

Sample output (illustrative placeholder, not a live result):

```text
=== 検索結果 ===

@username は Ruby の新しいバージョンについてポストしています。(sample text)

--- 引用元 ---
1. https://x.com/username/status/0000000000000000000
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
