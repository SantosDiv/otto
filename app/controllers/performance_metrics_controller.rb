class PerformanceMetricsController < ApplicationController
  before_action :authenticate_psychologist!

  def show
    render json: Performance::RequestLatencyMetrics.snapshot
  end
end
