# frozen_string_literal: true

RSpec.describe XSearch::Client do
  subject(:client) { described_class.new(api_key: "test_api_key") }

  let(:api_url) { XSearch::API_URL }
  let(:success_response) do
    {
      id: "resp_abc123",
      output: [
        {
          type: "message",
          role: "assistant",
          content: [
            {
              type: "output_text",
              text: "Rubyに関するポストが見つかりました。"
            }
          ]
        }
      ],
      citations: [
        "https://x.com/i/status/1234567890",
        "https://x.com/i/status/9876543210"
      ]
    }.to_json
  end
  let(:expected_citations) do
    [
      "https://x.com/i/status/1234567890",
      "https://x.com/i/status/9876543210"
    ]
  end

  describe "#search" do
    context "with keyword query" do
      before do
        stub_request(:post, api_url)
          .with(
            headers: {
              "Authorization" => "Bearer test_api_key",
              "Content-Type" => "application/json"
            }
          )
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "returns text" do
        result = client.search("Ruby")
        expect(result[:text]).to eq("Rubyに関するポストが見つかりました。")
      end

      it "returns citations" do
        result = client.search("Ruby")
        expect(result[:citations]).to eq(expected_citations)
      end

      it "sends default system prompt forbidding fabrication" do
        client.search("Ruby")
        expect(
          a_request(:post, api_url)
            .with { |req| JSON.parse(req.body)["input"][0] == { "role" => "system", "content" => XSearch::DEFAULT_SYSTEM_PROMPT } }
        ).to have_been_made
      end
    end

    context "with custom system prompt" do
      before do
        stub_request(:post, api_url)
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "appends custom prompt to default system prompt" do
        client.search("test", system_prompt: "時系列でまとめてください。")
        expect(
          a_request(:post, api_url)
            .with { |req| JSON.parse(req.body)["input"][0]["content"] == "#{XSearch::DEFAULT_SYSTEM_PROMPT}\n時系列でまとめてください。" }
        ).to have_been_made
      end
    end

    context "with user filter" do
      before do
        stub_request(:post, api_url)
          .with { |req| JSON.parse(req.body)["tools"][0]["allowed_x_handles"] == ["testuser"] }
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "sends allowed_x_handles in request" do
        result = client.search("test", users: ["testuser"])
        expect(result[:text]).not_to be_empty
      end
    end

    context "with date range" do
      before do
        stub_request(:post, api_url)
          .with do |req|
            body = JSON.parse(req.body)
            tool = body["tools"][0]
            tool["from_date"] == "2026-02-01" && tool["to_date"] == "2026-02-14"
          end
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "sends from_date and to_date in request" do
        result = client.search("test", from: "2026-02-01", to: "2026-02-14")
        expect(result[:text]).not_to be_empty
      end
    end

    context "with image understanding enabled" do
      before do
        stub_request(:post, api_url)
          .with { |req| JSON.parse(req.body)["tools"][0]["enable_image_understanding"] == true }
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "sends enable_image_understanding in request" do
        result = client.search("イラスト", images: true)
        expect(result[:text]).not_to be_empty
      end
    end

    context "with video understanding enabled" do
      before do
        stub_request(:post, api_url)
          .with { |req| JSON.parse(req.body)["tools"][0]["enable_video_understanding"] == true }
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "sends enable_video_understanding in request" do
        result = client.search("動画", videos: true)
        expect(result[:text]).not_to be_empty
      end
    end

    context "when API returns error" do
      before do
        stub_request(:post, api_url)
          .to_return(
            status: 401,
            body: { error: { message: "Invalid API key" } }.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "raises RuntimeError" do
        expect { client.search("test") }.to raise_error(RuntimeError, /API error \(401\)/)
      end
    end

    context "when citations are empty" do
      let(:no_citations_response) do
        {
          id: "resp_abc123",
          output: [
            {
              type: "message",
              role: "assistant",
              content: [
                { type: "output_text", text: "検索結果が見つかりませんでした。" }
              ]
            }
          ]
        }.to_json
      end

      before do
        stub_request(:post, api_url)
          .to_return(status: 200, body: no_citations_response, headers: { "Content-Type" => "application/json" })
      end

      it "returns empty citations array" do
        result = client.search("nonexistent")
        expect(result[:citations]).to eq([])
      end
    end
  end

  describe XSearch::CLI do
    subject(:cli) { described_class.new }

    context "when XAI_API_KEY is not set" do
      before { ENV.delete("XAI_API_KEY") }

      it "raises error about missing API key" do
        stub_const("ARGV", ["test query"])
        expect { cli.run }.to raise_error(RuntimeError, /XAI_API_KEY/)
      end
    end

    context "when query is empty without filters" do
      it "raises error about missing query" do
        stub_const("ARGV", [])
        expect { cli.run }.to raise_error(RuntimeError, /検索クエリを指定してください/)
      end
    end

    context "when query is empty with only --images" do
      it "raises error about missing query" do
        stub_const("ARGV", ["--images"])
        expect { cli.run }.to raise_error(RuntimeError, /検索クエリを指定してください/)
      end
    end

    context "when query is empty with only --videos" do
      it "raises error about missing query" do
        stub_const("ARGV", ["--videos"])
        expect { cli.run }.to raise_error(RuntimeError, /検索クエリを指定してください/)
      end
    end

    context "when query is empty with --user filter" do
      before do
        ENV["XAI_API_KEY"] = "test_api_key"
        stub_const("ARGV", ["--user", "@testuser"])
        stub_request(:post, api_url)
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "succeeds without error" do
        expect { cli.run }.not_to raise_error
      end

      it "sends default query to API" do
        cli.run
        expect(
          a_request(:post, api_url)
            .with { |req| JSON.parse(req.body)["input"][1]["content"] == XSearch::DEFAULT_QUERY }
        ).to have_been_made
      end
    end

    context "when query is empty with --from filter" do
      before do
        ENV["XAI_API_KEY"] = "test_api_key"
        stub_request(:post, api_url)
          .to_return(status: 200, body: success_response, headers: { "Content-Type" => "application/json" })
      end

      it "succeeds without error" do
        stub_const("ARGV", ["--from", "2026-02-01"])
        expect { cli.run }.not_to raise_error
      end
    end
  end
end
