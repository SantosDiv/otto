require "test_helper"

class PerformanceRequestLatencyMetricsTest < ActiveSupport::TestCase
  setup do
    Performance::RequestLatencyMetrics.reset!
  end

  test "computes p95 and target status" do
    [100, 120, 140, 160, 180, 200, 220, 240, 260, 280, 300, 320, 340, 360, 380, 520, 580, 640, 700, 900].each do |value|
      Performance::RequestLatencyMetrics.record(duration_ms: value, path: "/dashboard", method: "GET")
    end

    snapshot = Performance::RequestLatencyMetrics.snapshot

    assert_equal 20, snapshot[:sample_count]
    assert snapshot[:p95_ms] > 500
    assert_equal false, snapshot[:target_met]
    assert_equal 500.0, snapshot[:target_p95_ms]
  end

  test "keeps only latest samples within limit" do
    (Performance::RequestLatencyMetrics::SAMPLE_LIMIT + 20).times do |index|
      Performance::RequestLatencyMetrics.record(duration_ms: index + 1, path: "/patients", method: "GET")
    end

    snapshot = Performance::RequestLatencyMetrics.snapshot

    assert_equal Performance::RequestLatencyMetrics::SAMPLE_LIMIT, snapshot[:sample_count]
  end
end
