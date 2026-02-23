require "rails_helper"

RSpec.describe Llm::CircuitBreaker do
  let(:breaker) { described_class.new(provider: "openai", failure_threshold: 2, cooldown_seconds: 1) }

  before do
    breaker.reset!
    described_class.reset_all!
  end

  it "opens after threshold failures" do
    expect(breaker.open?).to be(false)

    breaker.record_failure
    expect(breaker.open?).to be(false)

    breaker.record_failure
    expect(breaker.open?).to be(true)
  end

  it "closes after cooldown" do
    breaker.record_failure
    breaker.record_failure
    expect(breaker.open?).to be(true)

    sleep 1.1

    expect(breaker.open?).to be(false)
  end
end
