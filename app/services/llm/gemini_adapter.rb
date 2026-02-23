require "cgi"

module Llm
  class GeminiAdapter < BaseAdapter
    private

    def default_model
      "gemini-1.5-flash"
    end

    def request_uri(model:)
      URI("https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{CGI.escape(api_key)}")
    end

    def headers
      {
        "Content-Type" => "application/json"
      }
    end

    def build_request_body(prompt:, model:, temperature:, max_tokens:)
      body = {
        contents: [
          {
            parts: [
              { text: prompt }
            ]
          }
        ]
      }

      generation_config = {}
      generation_config[:temperature] = temperature unless temperature.nil?
      generation_config[:maxOutputTokens] = max_tokens unless max_tokens.nil?
      body[:generationConfig] = generation_config if generation_config.any?

      body
    end

    def extract_content(response)
      response.fetch("candidates").first.fetch("content").fetch("parts").first.fetch("text")
    end
  end
end
