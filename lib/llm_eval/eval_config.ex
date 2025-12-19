defmodule LLMEval.EvalConfig do
  @moduledoc """
  Configuration struct for LLM evaluation tests.

  This struct holds all the configuration for a single test run, including
  the prompt, models to test, and assertions to run. It's built up during
  test execution using the process dictionary and then passed to the runner.

  ## Fields

  - `prompt` - The prompt string to send to the LLM(s)
  - `models` - List of model identifiers to test against
  - `assertions` - List of assertion checker functions to run on responses
  """

  @typedoc """
  Configuration for an LLM evaluation test.

  ## Fields

    * `:prompt` - The prompt text to send to the LLM
    * `:models` - List of model identifiers (e.g., `["openai:gpt-4o-mini"]`)
    * `:assertions` - List of functions that validate responses
  """
  @type t :: %__MODULE__{
          prompt: String.t(),
          models: [String.t()],
          assertions: [function()]
        }

  defstruct [
    :prompt,
    :models,
    :assertions
  ]

  @doc """
  Creates a new, empty configuration struct.

  This is called at the start of each `eval_llm` test to initialize
  the configuration that will be built up by helper functions.

  ## Returns

  A new `EvalConfig` struct with empty/default values.

  ## Example

      config = LLMEval.EvalConfig.new()
      # => %LLMEval.EvalConfig{prompt: "", models: [], assertions: []}
  """
  @spec new() :: t()
  def new do
    %LLMEval.EvalConfig{
      prompt: "",
      models: [],
      assertions: []
    }
  end
end
