class AgentMessagesController < ApplicationController
  before_action :authenticate_psychologist!

  def create
    prompt = params[:prompt].to_s.strip

    if prompt.blank?
      return redirect_back fallback_location: dashboard_path, alert: "Digite uma mensagem para o agente."
    end

    message_uid = SecureRandom.uuid
    assistant_target_id = "assistant_message_#{message_uid}"

    LlmStreamResponseJob.perform_later(
      psychologist_id: current_psychologist.id,
      prompt:,
      assistant_target_id:
    )

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.append(
            "agent_messages",
            partial: "dashboard/message",
            locals: { id: "user_message_#{message_uid}", role: :user, content: prompt }
          ),
          turbo_stream.append(
            "agent_messages",
            partial: "dashboard/message",
            locals: { id: assistant_target_id, role: :assistant, content: "Pensando..." }
          )
        ]
      end

      format.html { redirect_back fallback_location: dashboard_path, notice: "Mensagem enviada ao agente." }
    end
  end
end
