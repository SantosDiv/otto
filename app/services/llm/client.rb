module Llm
  class Client
    ADAPTERS = {
      openai: OpenaiAdapter,
      anthropic: AnthropicAdapter,
      gemini: GeminiAdapter
    }.freeze

    def self.call(...)
      new(...).call
    end

    def initialize(provider: default_provider, api_key: nil, adapter: nil)
      @provider = provider.to_s.downcase.to_sym
      @api_key = api_key
      @adapter = adapter
    end

    def call(prompt:, model: nil, temperature: nil, max_tokens: nil)
      adapter.generate(prompt:, model: model || adapter.default_model_name, temperature:, max_tokens:)
    end

    private

    attr_reader :provider, :api_key

    def adapter
      @adapter ||= adapter_class.new(api_key: fetch_api_key)
    end

    def adapter_class
      ADAPTERS.fetch(provider)
    rescue KeyError
      raise ArgumentError, "provider inválido: #{provider} (use: #{ADAPTERS.keys.join(', ')})"
    end

    def fetch_api_key
      return api_key if api_key.present?

      key = credentials_api_key
      return key if key.present?

      if Rails.env.production?
        raise ArgumentError, "API key não configurada em credentials para provider #{provider}"
      end

      key = env_api_key
      raise ArgumentError, "API key não configurada para provider #{provider}" if key.blank?

      key
    end

    def credentials_api_key
      Rails.application.credentials.dig(:llm, provider, :api_key)
    end

    def env_api_key
      ENV["#{provider.upcase}_API_KEY"]
    end

    def default_provider
      Rails.application.credentials.dig(:llm, :default_provider) || ENV["LLM_PROVIDER"] || :openai
    end
  end
end
