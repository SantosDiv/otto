require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "redirects dashboard when unauthenticated" do
    get dashboard_path

    assert_redirected_to new_psychologist_session_path
  end

  test "renders chat streaming panel for authenticated psychologist" do
    sign_in psychologists(:one)

    get dashboard_path

    assert_response :success
    assert_includes response.body, "Abrir chat Otto"
    assert_includes response.body, "agent_messages"
    assert_includes response.body, "P95 páginas"
  end
end
