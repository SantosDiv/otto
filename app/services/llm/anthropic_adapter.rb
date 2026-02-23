module Llm
  class AnthropicAdapter < BaseAdapter
    private

    def default_model
      "claude-3-5-sonnet-latest"
    end

    def request_uri(model:)
      URI("https://api.anthropic.com/v1/messages")
    end

    def headers
      {
        "Content-Type" => "application/json",
        "x-api-key" => api_key,
        "anthropic-version" => "2023-06-01"
      }
    end

    def build_request_body(prompt:, model:, temperature:, max_tokens:)
      body = {
        model:,
        max_tokens: max_tokens || 1024,
        messages: [{ role: "user", content: prompt }]
      }

      body[:temperature] = temperature unless temperature.nil?
      body
    end

    def extract_content(response)
      response.fetch("content").first.fetch("text")
    end
  end
end
