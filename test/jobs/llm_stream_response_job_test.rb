require "test_helper"

class LlmStreamResponseJobTest < ActiveJob::TestCase
  test "executes without raising errors" do
    psychologist = psychologists(:one)

    assert_nothing_raised do
      LlmStreamResponseJob.perform_now(
        psychologist_id: psychologist.id,
        prompt: "teste",
        assistant_target_id: "assistant_123"
      )
    end
  end
end
