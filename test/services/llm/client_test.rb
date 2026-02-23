require "test_helper"

class LlmClientTest < ActiveSupport::TestCase
  test "raises for unsupported provider" do
    error = assert_raises(ArgumentError) do
      Llm::Client.new(provider: :invalid).call(prompt: "teste")
    end

    assert_includes error.message, "provider inválido"
  end

  test "raises when api key is missing" do
    with_env("OPENAI_API_KEY" => nil) do
      error = assert_raises(ArgumentError) do
        Llm::Client.new(provider: :openai).call(prompt: "teste")
      end

      assert_includes error.message, "API key não configurada"
    end
  end

  test "uses provider default model and forwards params" do
    fake_adapter = Class.new do
      attr_reader :received

      def default_model_name
        "fake-model"
      end

      def generate(prompt:, model:, temperature:, max_tokens:)
        @received = { prompt:, model:, temperature:, max_tokens: }
        Llm::Response.new(success?: true, content: "ok", provider: "openai", model:, raw: {}, error: nil)
      end
    end.new

    result = Llm::Client.new(provider: :openai, adapter: fake_adapter).call(prompt: "olá", temperature: 0.2, max_tokens: 120)

    assert result.success?
    assert_equal "ok", result.content
    assert_equal(
      { prompt: "olá", model: "fake-model", temperature: 0.2, max_tokens: 120 },
      fake_adapter.received
    )
  end

  private

  def with_env(values)
    old_values = values.keys.index_with { |key| ENV[key] }
    values.each { |key, value| ENV[key] = value }
    yield
  ensure
    old_values.each { |key, value| ENV[key] = value }
  end
end
