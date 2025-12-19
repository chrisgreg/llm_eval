defmodule LLMEval.DSL do
  @moduledoc """
  Provides the DSL macros for writing LLM tests.

  This module contains the core macros that power the LLMEval testing DSL:
  - `eval_llm/2` - Defines an LLM evaluation test
  - `default_models/1` - Sets default models for all tests in a module
  - `expect/1` - Defines expectations (assertions) for test responses

  These macros are automatically imported when you `use LLMEval`.
  """

  @doc """
  Sets default models for all `eval_llm` tests in the current module.

  This is useful when most of your tests use the same model(s). Individual tests
  can still override the default by specifying their own `models`.

  ## Parameters

  - `model_list` - A list of model identifiers (e.g., `["openai:gpt-4o-mini"]`)

  ## Example

      defmodule MyTest do
        use ExUnit.Case
        use LLMEval

        default_models ["openai:gpt-4o-mini"]

        eval_llm "test 1" do
          prompt "What is 2+2?"
          # Uses default: openai:gpt-4o-mini
        end

        eval_llm "test 2" do
          prompt "Capital of France?"
          models ["anthropic:claude-3-5-sonnet"]  # Override
        end
      end
  """
  defmacro default_models(model_list) do
    quote do
      @default_llm_models unquote(model_list)
    end
  end

  @doc """
  Defines an LLM evaluation test.

  This macro generates an ExUnit test that:
  1. Collects configuration (prompt, models, assertions) from the block
  2. Makes LLM API calls for each model
  3. Runs assertions against each response
  4. Reports failures with detailed error messages

  The test is automatically tagged with `:llm` to allow cost control via
  ExUnit's tag filtering.

  ## Parameters

  - `name` - A descriptive name for the test (becomes the ExUnit test name)
  - `block` - A block containing the test configuration

  ## Test Configuration

  Within the block, you can use:
  - `prompt/1` - Set the prompt to send to the LLM
  - `models/1` - Set which models to test (optional if `default_models` is set)
  - `expect/1` - Define assertions to run on the responses

  ## Example

      eval_llm "basic math" do
        prompt "What is 2+2?"
        models ["openai:gpt-4o-mini"]

        expect do
          contains "4"
          excludes "5"
        end
      end

  ## Cost Control

  All `eval_llm` tests are tagged with `:llm`. Configure `test/test_helper.exs`:

      ExUnit.start(exclude: [:llm])

  Then run selectively:

      mix test              # Skip expensive LLM tests
      mix test --only llm   # Run only LLM tests
  """
  defmacro eval_llm(name, do: block) do
    quote do
      import LLMEval.Helpers

      @tag :llm
      test unquote(name) do
        Process.put(:eval_llm_config, LLMEval.EvalConfig.new())
        unquote(block)
        config = Process.get(:eval_llm_config)

        config =
          if config.models == [] do
            %{config | models: @default_llm_models}
          else
            config
          end

        LLMEval.Runner.run(config)
      end
    end
  end

  @doc """
  Defines expectations (assertions) for LLM responses.

  This macro creates a context where you can use assertion helpers like
  `contains/1`, `excludes/1`, and `matches/1` to validate LLM responses.

  Assertions are collected and run against each model's response. If any
  assertion fails, the test fails with a detailed error message showing
  which model failed and why.

  ## Parameters

  - `block` - A block containing assertion calls

  ## Available Assertions

  - `contains/1` - Response must contain the given text
  - `excludes/1` - Response must NOT contain the given text
  - `matches/1` - Response must match the given regex

  ## Example

      expect do
        contains "Paris"
        excludes "London"
        matches ~r/capital of France/i
      end

  ## Multiple Assertions

  You can have multiple assertions in one `expect` block. All assertions
  must pass for the test to succeed:

      expect do
        contains "refund"
        contains "30 days"
        excludes "always"
      end
  """
  defmacro expect(do: block) do
    quote do
      import LLMEval.Helpers, only: [contains: 1, excludes: 1, matches: 1]
      unquote(block)
    end
  end
end
