defmodule LLMEval.DSLTest do
  use ExUnit.Case
  use LLMEval

  llm_eval "simple test" do
    prompt("What is the capital of France?")
    models(["openai:gpt-4o-mini"])

    expect do
      contains("Paris")
    end
  end

  llm_eval "wrong test" do
    prompt("What is the capital of France?")
    models(["openai:gpt-4o-mini"])

    expect do
      excludes("London")
    end
  end
end
