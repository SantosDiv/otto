module Llm
  class CircuitBreaker
    DEFAULT_FAILURE_THRESHOLD = 3
    DEFAULT_COOLDOWN_SECONDS = 60
    @fallback_states = {}

    def initialize(provider:, failure_threshold: DEFAULT_FAILURE_THRESHOLD, cooldown_seconds: DEFAULT_COOLDOWN_SECONDS)
      @provider = provider
      @failure_threshold = failure_threshold
      @cooldown_seconds = cooldown_seconds
    end

    def open?
      return false if opened_at.blank?
      return false if cooldown_elapsed?

      true
    end

    def record_failure
      data = state
      failures = data["failures"].to_i + 1
      opened = failures >= failure_threshold ? Time.current.to_i : data["opened_at"]

      write_state({ "failures" => failures, "opened_at" => opened })
    end

    def record_success
      reset!
    end

    def reset!
      Rails.cache.delete(cache_key)
      fallback_states.delete(cache_key)
    end

    def self.reset_all!
      @fallback_states = {}
    end

    private

    attr_reader :provider, :failure_threshold, :cooldown_seconds

    def state
      cached = Rails.cache.read(cache_key)
      return cached if cached.present?

      fallback_states[cache_key] || { "failures" => 0, "opened_at" => nil }
    end

    def opened_at
      value = state["opened_at"]
      return nil if value.blank?

      Time.zone.at(value)
    end

    def cooldown_elapsed?
      Time.current >= (opened_at + cooldown_seconds.seconds)
    end

    def cache_key
      "llm:circuit_breaker:#{provider}"
    end

    def write_state(value)
      Rails.cache.write(cache_key, value)
      fallback_states[cache_key] = value
    end

    def fallback_states
      self.class.instance_variable_get(:@fallback_states)
    end
  end
end
