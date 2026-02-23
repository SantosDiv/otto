class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_current_psychologist
  after_action :reset_current_attributes
  around_action :track_request_timing

  private

  def set_current_psychologist
    Current.psychologist = warden.user(:psychologist)
  end

  def reset_current_attributes
    Current.reset
  end

  def track_request_timing
    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    yield
  ensure
    finished_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    elapsed_ms = ((finished_at - started_at) * 1000).round(1)

    response.set_header("Server-Timing", "app;dur=#{elapsed_ms}")
    response.set_header("X-App-Response-Time", "#{elapsed_ms}ms")

    metrics = Performance::RequestLatencyMetrics.record(
      duration_ms: elapsed_ms,
      path: request.path,
      method: request.request_method
    )

    if elapsed_ms > 500
      Rails.logger.warn("Slow request detected: #{request.request_method} #{request.fullpath} (#{elapsed_ms}ms)")
    end

    if metrics[:sample_count] >= 20 && metrics[:target_met] == false
      Rails.logger.warn("P95 target exceeded: #{metrics[:p95_ms]}ms (target: #{metrics[:target_p95_ms]}ms)")
    end
  end
end
