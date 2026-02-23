module Llm
  Response = Struct.new(:success?, :content, :provider, :model, :raw, :error, keyword_init: true)
end
