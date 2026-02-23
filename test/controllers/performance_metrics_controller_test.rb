require "test_helper"

class PerformanceMetricsControllerTest < ActionDispatch::IntegrationTest
  test "redirects when unauthenticated" do
    get "/metrics/performance"

    assert_redirected_to new_psychologist_session_path
  end

  test "returns performance snapshot as json when authenticated" do
    sign_in psychologists(:one)

    get "/metrics/performance"

    assert_response :success
    assert_equal "application/json", response.media_type

    json = JSON.parse(response.body)
    assert json.key?("sample_count")
    assert json.key?("p95_ms")
    assert json.key?("target_met")
  end
end
