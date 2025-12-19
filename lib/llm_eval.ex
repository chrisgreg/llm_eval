defmodule LLMEval do
  @moduledoc """
  A testing library for LLMs with a clean DSL, built on top of ReqLLM.

  LLMEval provides a simple way to write expressive tests for your LLM integrations
  with built-in assertions, multi-model testing, and automatic test tagging for cost control.

  ## Features

  - **Clean DSL** - Write tests that look natural and expressive
  - **Multi-model testing** - Test the same prompt across different models
  - **Default models** - Set default models once per test module
  - **Built-in assertions** - `contains`, `matches`, `excludes` and more
  - **ExUnit integration** - Works seamlessly with `mix test`
  - **Cost control** - All tests tagged with `:llm` for selective execution

  ## Quick Example

      defmodule MyApp.LLMTest do
        use ExUnit.Case
        use LLMEval

        default_models ["openai:gpt-4o-mini"]

        eval_llm "basic test" do
          prompt "What is 2+2?"

          expect do
            contains "4"
          end
        end
      end

  ## Cost Control

  LLM tests can be expensive! Configure your `test/test_helper.exs` to exclude
  LLM tests by default:

      ExUnit.start(exclude: [:llm])

  Then run tests selectively:

      mix test              # Skip LLM tests
      mix test --only llm   # Run only LLM tests
      mix test --include llm # Run all tests

  See `LLMEval.DSL` for available macros and `LLMEval.Assertions` for assertion helpers.
  """

  @doc """
  Sets up the LLMEval DSL in your test module.

  When you `use LLMEval`, it imports the DSL macros from `LLMEval.DSL`,
  giving you access to `eval_llm/2`, `default_models/1`, and `expect/1`.

  ## Example

      defmodule MyTest do
        use ExUnit.Case
        use LLMEval

        eval_llm "test name" do
          prompt "..."
          expect do
            contains "..."
          end
        end
      end
  """
  defmacro __using__(_opts) do
    quote do
      import LLMEval.DSL
    end
  end
end
