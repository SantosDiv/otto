require "rails_helper"

RSpec.describe Llm::Client do
  it "raises for unsupported provider" do
    expect {
      described_class.new(provider: :invalid).call(prompt: "teste")
    }.to raise_error(ArgumentError, /provider inválido/)
  end

  it "raises when api key is missing" do
    original_value = ENV["OPENAI_API_KEY"]
    ENV["OPENAI_API_KEY"] = nil

    expect {
      described_class.new(provider: :openai).call(prompt: "teste")
    }.to raise_error(ArgumentError, /API key não configurada/)
  ensure
    ENV["OPENAI_API_KEY"] = original_value
  end
end
