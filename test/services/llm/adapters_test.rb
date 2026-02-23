require "test_helper"

class LlmAdaptersTest < ActiveSupport::TestCase
  setup do
    Rails.cache.clear
    Llm::CircuitBreaker.reset_all!
  end

  class OpenaiAdapterSuccess < Llm::OpenaiAdapter
    private

    def perform_request(body:, model:)
      { "choices" => [{ "message" => { "content" => "resposta openai" } }] }
    end
  end

  class AnthropicAdapterSuccess < Llm::AnthropicAdapter
    private

    def perform_request(body:, model:)
      { "content" => [{ "text" => "resposta anthropic" }] }
    end
  end

  class GeminiAdapterSuccess < Llm::GeminiAdapter
    private

    def perform_request(body:, model:)
      { "candidates" => [{ "content" => { "parts" => [{ "text" => "resposta gemini" }] } }] }
    end
  end

  class OpenaiAdapterFailure < Llm::OpenaiAdapter
    private

    def perform_request(body:, model:)
      raise "timeout"
    end
  end

  class OpenaiAdapterRetryable < Llm::OpenaiAdapter
    attr_reader :calls

    def initialize(api_key:)
      super
      @calls = 0
    end

    private

    def perform_request(body:, model:)
      @calls += 1
      raise Llm::BaseAdapter::RetryableRequestError, "timeout" if calls < 3

      { "choices" => [{ "message" => { "content" => "ok after retry" } }] }
    end
  end

  test "openai adapter returns normalized response" do
    adapter = OpenaiAdapterSuccess.new(api_key: "test-key")
    result = adapter.generate(prompt: "Olá")

    assert result.success?
    assert_includes result.provider, "openai"
    assert_equal "resposta openai", result.content
    assert_equal "gpt-4o-mini", result.model
    assert_equal({ "choices" => [{ "message" => { "content" => "resposta openai" } }] }, result.raw)
  end

  test "anthropic adapter returns normalized response" do
    adapter = AnthropicAdapterSuccess.new(api_key: "test-key")
    result = adapter.generate(prompt: "Olá")

    assert result.success?
    assert_includes result.provider, "anthropic"
    assert_equal "resposta anthropic", result.content
    assert_equal "claude-3-5-sonnet-latest", result.model
    assert_equal({ "content" => [{ "text" => "resposta anthropic" }] }, result.raw)
  end

  test "gemini adapter returns normalized response" do
    adapter = GeminiAdapterSuccess.new(api_key: "test-key")
    result = adapter.generate(prompt: "Olá")

    assert result.success?
    assert_includes result.provider, "gemini"
    assert_equal "resposta gemini", result.content
    assert_equal "gemini-1.5-flash", result.model
    assert_equal({ "candidates" => [{ "content" => { "parts" => [{ "text" => "resposta gemini" }] } }] }, result.raw)
  end

  test "adapter returns failed response on exception" do
    adapter = OpenaiAdapterFailure.new(api_key: "test-key")
    result = adapter.generate(prompt: "Olá")

    assert_not result.success?
    assert_equal "timeout", result.error
    assert_nil result.content
  end

  test "adapter retries retryable failures" do
    adapter = OpenaiAdapterRetryable.new(api_key: "test-key")

    result = adapter.generate(prompt: "Olá")

    assert result.success?
    assert_equal "ok after retry", result.content
    assert_equal 3, adapter.calls
  end

  test "adapter fails fast when circuit is open" do
    adapter = OpenaiAdapterFailure.new(api_key: "test-key")

    3.times { adapter.generate(prompt: "falha") }
    result = adapter.generate(prompt: "falha")

    assert_not result.success?
    assert_includes result.error, "circuit breaker"
  end
end
