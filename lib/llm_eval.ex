defmodule LLMEval do
  @moduledoc """
  Documentation for `LlmEval`.
  """

  defmacro __using__(_opts) do
    quote do
      import LLMEval.DSL
    end
  end
end
