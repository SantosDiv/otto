require "test_helper"

class LlmCircuitBreakerTest < ActiveSupport::TestCase
  setup do
    @breaker = Llm::CircuitBreaker.new(provider: "openai", failure_threshold: 2, cooldown_seconds: 1)
    @breaker.reset!
  end

  test "opens after failure threshold" do
    assert_not @breaker.open?

    @breaker.record_failure
    assert_not @breaker.open?

    @breaker.record_failure
    assert @breaker.open?
  end

  test "closes after cooldown" do
    @breaker.record_failure
    @breaker.record_failure
    assert @breaker.open?

    sleep 1.1

    assert_not @breaker.open?
  end

  test "resets on success" do
    @breaker.record_failure
    @breaker.record_failure
    assert @breaker.open?

    @breaker.record_success

    assert_not @breaker.open?
  end
end
