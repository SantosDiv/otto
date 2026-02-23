class LlmStreamResponseJob < ApplicationJob
  queue_as :default

  def perform(psychologist_id:, prompt:, assistant_target_id:)
    psychologist = Psychologist.find(psychologist_id)
    stream_name = [ psychologist, :agent_chat ]

    Turbo::StreamsChannel.broadcast_replace_to(
      stream_name,
      target: assistant_target_id,
      partial: "dashboard/message",
      locals: { id: assistant_target_id, role: :assistant, content: "Conectando ao provedor LLM..." }
    )

    result = Llm::Client.new.call(prompt:)
    content = result.success? ? result.content.to_s : "Erro ao gerar resposta: #{result.error}"

    chunks = chunk_content(content)
    partial_content = ""

    chunks.each do |chunk|
      partial_content << chunk

      Turbo::StreamsChannel.broadcast_replace_to(
        stream_name,
        target: assistant_target_id,
        partial: "dashboard/message",
        locals: { id: assistant_target_id, role: :assistant, content: partial_content }
      )
    end
  rescue StandardError => e
    Turbo::StreamsChannel.broadcast_replace_to(
      [ Psychologist.find(psychologist_id), :agent_chat ],
      target: assistant_target_id,
      partial: "dashboard/message",
      locals: { id: assistant_target_id, role: :assistant, content: "Erro ao gerar resposta: #{e.message}" }
    )
  end

  private

  def chunk_content(content)
    words = content.split(/(\s+)/)
    return [ content ] if words.empty?

    words.each_slice(8).map(&:join)
  end
end
