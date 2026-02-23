require "test_helper"

class GoogleCalendarsControllerTest < ActionDispatch::IntegrationTest
  test "redirects connect when unauthenticated" do
    get connect_google_calendar_path

    assert_redirected_to new_psychologist_session_path
  end

  test "rejects callback with invalid state" do
    sign_in psychologists(:one)

    get google_calendar_callback_path, params: { code: "abc", state: "invalid" }

    assert_redirected_to dashboard_path
    follow_redirect!
    assert_includes response.body, "Falha de validação do OAuth Google Calendar"
  end

  test "sync reports error when disconnected" do
    sign_in psychologists(:two)

    post sync_google_calendar_path

    assert_redirected_to dashboard_path
    follow_redirect!
    assert_includes response.body, "Google Calendar não está conectado"
  end
end
