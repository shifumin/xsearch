# CLAUDE.md

## Project Overview

CLI tool for searching X (Twitter) posts using the Grok (xAI) API.

## Technology Stack

| Category | Technology |
|----------|-----------|
| Language | Ruby 4.0.1 (managed by mise) |
| API | xAI Responses API (`POST https://api.x.ai/v1/responses`) |
| Model | `grok-4-1-fast` |
| HTTP | `net/http` (stdlib) |
| Test | RSpec + WebMock |
| Linter | RuboCop |

## Development Commands

```bash
# Install dependencies
mise exec -- bundle install

# RuboCop
mise exec -- bundle exec rubocop

# RSpec
mise exec -- bundle exec rspec

# Run (see README.md for full options)
mise exec -- ruby xsearch.rb "search query"
mise exec -- ruby xsearch.rb -u @username -i -v "search query"
mise exec -- ruby xsearch.rb -u @username                       # Filter-only (no query)
```

## Environment Variables

| Variable | Description | Location |
|----------|-------------|----------|
| `XAI_API_KEY` | xAI API key | `mise.local.toml` |

## Architecture

- `XSearch::Client` - Handles communication with the xAI Responses API
- `XSearch::CLI` - CLI argument parsing and main execution

## Coding Conventions

- Follow RuboCop configuration (`.rubocop.yml`)
- Use double quotes for strings
- Add YARD comments to public methods
