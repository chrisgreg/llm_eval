defmodule MyTest do
  use LLMEval

  llm_eval "simple test" do
    prompt("What is the capital of France?")
    models(["openai:gpt-5.2"])

    expect do
      contains("Paris")
    end
  end

  llm_eval "wrong test" do
    prompt("What is the capital of France?")
    models(["openai:gpt-5.2"])

    expect do
      contains("London")
    end
  end
end
