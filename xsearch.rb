# frozen_string_literal: true

require "net/http"
require "json"
require "optparse"
require "uri"

module XSearch
  API_URL = "https://api.x.ai/v1/responses"
  DEFAULT_MODEL = "grok-4-1-fast"
  DEFAULT_QUERY = "ポストを検索して表示してください"
  DEFAULT_SYSTEM_PROMPT = "日本語で回答してください。x_search の検索結果で実際に確認できたポストのみを根拠とし、" \
                          "該当ポストが見つからない場合は推測や創作をせず「該当なし」と回答してください。"

  # xAI Responses APIと通信するクライアント
  class Client
    # @param api_key [String] xAI APIキー
    # @param model [String] 使用するモデル名
    def initialize(api_key:, model: DEFAULT_MODEL)
      @api_key = api_key
      @model = model
    end

    # @param query [String] 検索クエリ
    # @param options [Hash] x_searchのフィルタオプション
    # @return [Hash] パース済みのレスポンス（:text, :citations）
    # @raise [RuntimeError] APIエラー時
    def search(query, options = {})
      body = build_request_body(query, options)
      response = post_request(body)
      parse_response(response)
    end

    private

    # @param query [String] 検索クエリ
    # @param options [Hash] x_searchのフィルタオプション
    # @return [Hash] リクエストボディ
    def build_request_body(query, options)
      system_content = DEFAULT_SYSTEM_PROMPT
      system_content = "#{system_content}\n#{options[:system_prompt]}" if options[:system_prompt]
      {
        model: @model,
        input: [
          { role: "system", content: system_content },
          { role: "user", content: query }
        ],
        tools: [build_x_search_tool(options)]
      }
    end

    def build_x_search_tool(options)
      tool = { type: "x_search" }
      tool[:allowed_x_handles] = options[:users] if options[:users]&.any?
      tool[:excluded_x_handles] = options[:excludes] if options[:excludes]&.any?
      tool[:from_date] = options[:from] if options[:from]
      tool[:to_date] = options[:to] if options[:to]
      tool[:enable_image_understanding] = true if options[:images]
      tool[:enable_video_understanding] = true if options[:videos]
      tool
    end

    # @param body [Hash] リクエストボディ
    # @return [Net::HTTPResponse] HTTPレスポンス
    # @raise [RuntimeError] HTTPエラー時
    def post_request(body)
      uri = URI(API_URL)
      request = Net::HTTP::Post.new(uri)
      request["Authorization"] = "Bearer #{@api_key}"
      request["Content-Type"] = "application/json"
      request.body = body.to_json

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, read_timeout: 120) do |http|
        http.request(request)
      end

      unless response.is_a?(Net::HTTPSuccess)
        error_body = begin
          JSON.parse(response.body)
        rescue JSON::ParserError
          response.body
        end
        raise "API error (#{response.code}): #{error_body}"
      end

      response
    end

    # @param response [Net::HTTPResponse] HTTPレスポンス
    # @return [Hash] パース済みレスポンス（:text, :citations）
    def parse_response(response)
      data = JSON.parse(response.body)

      text = extract_text(data)
      citations = data["citations"] || []

      { text: text, citations: citations }
    end

    # @param data [Hash] パース済みJSONレスポンス
    # @return [String] 出力テキスト
    def extract_text(data)
      output = data["output"] || []
      output.filter_map do |item|
        next unless item["type"] == "message" || item["role"] == "assistant"

        extract_content_text(item["content"])
      end.join("\n")
    end

    def extract_content_text(content)
      case content
      when String
        content
      when Array
        content.filter_map { |c| c["text"] if c["type"] == "output_text" }.join
      end
    end
  end

  # CLI引数パースとメイン処理
  class CLI
    # @return [void]
    def run
      options = parse_options
      validate!(options)

      query = options[:query].empty? ? DEFAULT_QUERY : options[:query]
      client = Client.new(api_key: options[:api_key], model: options[:model])
      result = client.search(query, options)

      display(result)
    end

    private

    # @return [Hash] パース済みオプション
    def parse_options
      options = { model: DEFAULT_MODEL, users: [], excludes: [] }

      parser = build_parser(options)
      parser.parse!

      options[:query] = ARGV.join(" ")
      options[:api_key] = ENV.fetch("XAI_API_KEY", nil)
      options
    end

    # @param options [Hash] オプションハッシュ（パーサーが値を書き込む）
    # @return [OptionParser] パーサー
    def build_parser(options)
      OptionParser.new do |opts|
        opts.banner = "Usage: xsearch [options] [QUERY]"

        opts.on("-u", "--user HANDLE", "検索対象ユーザー（複数指定可）") do |handle|
          options[:users] << handle.delete_prefix("@")
        end

        opts.on("-e", "--exclude HANDLE", "除外ユーザー（複数指定可）") do |handle|
          options[:excludes] << handle.delete_prefix("@")
        end

        opts.on("-f", "--from DATE", "検索開始日（YYYY-MM-DD）") do |date|
          options[:from] = date
        end

        opts.on("-t", "--to DATE", "検索終了日（YYYY-MM-DD）") do |date|
          options[:to] = date
        end

        opts.on("-i", "--images", "画像理解を有効化") do
          options[:images] = true
        end

        opts.on("-v", "--videos", "動画理解を有効化") do
          options[:videos] = true
        end

        opts.on("-s", "--system-prompt PROMPT", "追加のシステムプロンプト") do |prompt|
          options[:system_prompt] = prompt
        end

        opts.on("-m", "--model MODEL", "使用モデル（デフォルト: #{DEFAULT_MODEL}）") do |model|
          options[:model] = model
        end

        opts.on("-h", "--help", "ヘルプを表示") do
          puts opts
          exit
        end
      end
    end

    # @param options [Hash] バリデーション対象のオプション
    # @return [void]
    # @raise [RuntimeError] バリデーションエラー時
    def validate!(options)
      raise "XAI_API_KEY が設定されていません。mise.local.toml に設定してください。" if options[:api_key].nil? || options[:api_key].empty?

      if options[:query].empty? && !search_filters?(options)
        raise "検索クエリを指定してください。フィルタ（--user, --from 等）を指定すればクエリなしでも検索できます。\nUsage: xsearch [options] [QUERY]"
      end

      return unless options[:users].any? && options[:excludes].any?

      raise "allowed_x_handles と excluded_x_handles は同時に使用できません。"
    end

    # @param options [Hash] オプション
    # @return [Boolean] 検索フィルタが指定されているか
    def search_filters?(options)
      options[:users].any? || options[:excludes].any? || options[:from] || options[:to]
    end

    # @param result [Hash] 検索結果（:text, :citations）
    # @return [void]
    def display(result)
      puts "=== 検索結果 ==="
      puts
      puts result[:text]

      return if result[:citations].empty?

      puts
      puts "--- 引用元 ---"
      result[:citations].each_with_index do |url, i|
        puts "#{i + 1}. #{url}"
      end
    end
  end
end

XSearch::CLI.new.run if $PROGRAM_NAME == __FILE__
