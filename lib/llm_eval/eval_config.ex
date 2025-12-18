defmodule LLMEval.EvalConfig do
  defstruct [
    :prompt,
    :models,
    :assertions
  ]

  def new do
    %LLMEval.EvalConfig{
      prompt: "",
      models: [],
      assertions: []
    }
  end
end
