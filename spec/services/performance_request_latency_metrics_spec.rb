require "rails_helper"

RSpec.describe Performance::RequestLatencyMetrics do
  before { described_class.reset! }

  it "computes p95 and target status" do
    [100, 120, 140, 160, 180, 200, 220, 240, 260, 280, 300, 320, 340, 360, 380, 520, 580, 640, 700, 900].each do |value|
      described_class.record(duration_ms: value, path: "/dashboard", method: "GET")
    end

    snapshot = described_class.snapshot

    expect(snapshot[:sample_count]).to eq(20)
    expect(snapshot[:p95_ms]).to be > 500
    expect(snapshot[:target_met]).to be(false)
  end
end
