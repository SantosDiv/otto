class DashboardController < ApplicationController
  before_action :authenticate_psychologist!

  def index
    @performance_metrics = Performance::RequestLatencyMetrics.snapshot
  end
end
