require "test_helper"

class AgentMessagesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @psychologist = psychologists(:one)
    sign_in @psychologist
  end

  test "enqueues streaming job and returns turbo stream" do
    assert_enqueued_with(job: LlmStreamResponseJob) do
      post agent_messages_path,
           params: { prompt: "Resumo da sessão" },
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "agent_messages"
    assert_includes response.body, "Pensando..."
    assert_includes response.body, "Resumo da sessão"
  end

  test "redirects with alert when prompt is blank" do
    post agent_messages_path, params: { prompt: "   " }, headers: { "Referer" => patients_url }

    assert_redirected_to patients_url
    follow_redirect!
    assert_includes response.body, "Digite uma mensagem para o agente"
  end
end
