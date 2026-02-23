module Performance
  class RequestLatencyMetrics
    CACHE_KEY = "performance:request_latency_samples:v1".freeze
    SAMPLE_LIMIT = 500
    @fallback_samples = []

    class << self
      def record(duration_ms:, path:, method:)
        sample = {
          "duration_ms" => duration_ms.to_f,
          "path" => path.to_s,
          "method" => method.to_s,
          "recorded_at" => Time.current.iso8601
        }

        samples = read_samples
        samples << sample
        samples = samples.last(SAMPLE_LIMIT)
        write_samples(samples)

        snapshot(samples)
      end

      def snapshot(samples = nil)
        samples ||= read_samples
        durations = samples.filter_map { |sample| sample["duration_ms"]&.to_f }

        {
          sample_count: durations.size,
          p50_ms: percentile(durations, 50),
          p95_ms: percentile(durations, 95),
          max_ms: durations.max&.round(1),
          target_p95_ms: 500.0,
          target_met: durations.empty? ? true : percentile(durations, 95) <= 500.0
        }
      end

      def reset!
        Rails.cache.delete(CACHE_KEY)
        @fallback_samples = []
      end

      private

      def read_samples
        cached_samples = Rails.cache.read(CACHE_KEY)
        return cached_samples if cached_samples.present?

        @fallback_samples || []
      end

      def write_samples(samples)
        Rails.cache.write(CACHE_KEY, samples)
        @fallback_samples = samples
      end

      def percentile(values, percentile_value)
        return nil if values.empty?

        sorted = values.sort
        rank = (percentile_value / 100.0) * (sorted.length - 1)
        lower_index = rank.floor
        upper_index = rank.ceil

        if lower_index == upper_index
          sorted[lower_index].round(1)
        else
          lower = sorted[lower_index]
          upper = sorted[upper_index]
          interpolated = lower + (upper - lower) * (rank - lower_index)
          interpolated.round(1)
        end
      end
    end
  end
end
