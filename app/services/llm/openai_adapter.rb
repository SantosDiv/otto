module Llm
  class OpenaiAdapter < BaseAdapter
    private

    def default_model
      "gpt-4o-mini"
    end

    def request_uri(model:)
      URI("https://api.openai.com/v1/chat/completions")
    end

    def build_request_body(prompt:, model:, temperature:, max_tokens:)
      body = {
        model:,
        messages: [{ role: "user", content: prompt }]
      }

      body[:temperature] = temperature unless temperature.nil?
      body[:max_tokens] = max_tokens unless max_tokens.nil?
      body
    end

    def extract_content(response)
      response.fetch("choices").first.fetch("message").fetch("content")
    end
  end
end
