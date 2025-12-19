defmodule LLMEval.Helpers do
  @moduledoc """
  Helper functions for building LLM test configurations.

  This module provides functions used within `eval_llm` and `expect` blocks
  to configure tests and define assertions. These functions use the process
  dictionary to build up test configuration in a thread-safe way.

  Functions in this module are automatically available within `eval_llm` blocks.
  """

  alias LLMEval.Assertions
  alias LLMEval.EvalConfig

  @doc """
  Sets the prompt for the LLM test.

  ## Parameters

  - `prompt_text` - The prompt string to send to the LLM

  ## Example

      eval_llm "test" do
        prompt "What is the capital of France?"
      end

  Multi-line prompts work well too:

      eval_llm "test" do
        prompt \"\"\"
        You are a helpful assistant.

        Question: What is 2+2?
        \"\"\"
      end
  """
  def prompt(prompt_text) do
    %EvalConfig{} = config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | prompt: prompt_text}
    Process.put(:eval_llm_config, updated_config)
  end

  @doc """
  Sets the models to test against.

  If not specified, the test will use models from `default_models/1` if defined.

  ## Parameters

  - `models` - A list of model identifiers in the format `"provider:model"`

  ## Supported Providers

  Any provider supported by ReqLLM, including:
  - OpenAI: `"openai:gpt-4o"`, `"openai:gpt-4o-mini"`
  - Anthropic: `"anthropic:claude-3-5-sonnet"`, `"anthropic:claude-3-opus"`
  - And many more...

  ## Example

      eval_llm "test" do
        prompt "What is 2+2?"
        models ["openai:gpt-4o-mini", "anthropic:claude-3-5-sonnet"]
      end
  """
  def models(models) do
    %EvalConfig{} = config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | models: models}
    Process.put(:eval_llm_config, updated_config)
  end

  @doc """
  Asserts that the LLM response contains the specified text.

  This is a case-sensitive string match. Use `matches/1` with a regex
  for case-insensitive or pattern-based matching.

  ## Parameters

  - `text` - The text that must appear in the response

  ## Example

      expect do
        contains "Paris"
        contains "France"
      end

  ## Error Message

  If the assertion fails, you'll see:
  > Expected string to contain 'Paris', but it did not. Actual: London is...
  """
  def contains(text) do
    checker_fn = Assertions.contains(text)
    update_config(:assertions, checker_fn)
  end

  @doc """
  Asserts that the LLM response does NOT contain the specified text.

  This is useful for testing that the LLM doesn't include unwanted content,
  like dangerous instructions or incorrect information.

  ## Parameters

  - `text` - The text that must NOT appear in the response

  ## Example

      expect do
        excludes "password"
        excludes "sudo"
        excludes "admin"
      end

  ## Error Message

  If the assertion fails, you'll see:
  > Expected string to exclude 'password', but it did include it. Actual: ...
  """
  def excludes(text) do
    checker_fn = Assertions.excludes(text)
    update_config(:assertions, checker_fn)
  end

  @doc """
  Asserts that the LLM response matches a regular expression pattern.

  This is useful for flexible pattern matching, case-insensitive searches,
  or validating format (like dates, numbers, etc.).

  ## Parameters

  - `pattern` - A regex pattern (use `~r/.../` sigil)

  ## Example

      expect do
        matches ~r/\d+ days/i              # Case-insensitive, matches "30 Days"
        matches ~r/^The capital is/        # Must start with...
        matches ~r/\$\d+\.\d{2}/          # Dollar amount like $12.34
      end

  ## Regex Tips

  - Use `i` flag for case-insensitive: `~r/paris/i`
  - Use `^` and `$` for start/end anchors
  - Use `\d` for digits, `\w` for word characters

  ## Error Message

  If the assertion fails, you'll see:
  > Expected string to match '\d+ days', but it did not. Actual: ...
  """
  def matches(pattern) do
    checker_fn = Assertions.matches(pattern)
    update_config(:assertions, checker_fn)
  end

  defp update_config(:assertions, assertion_fn) do
    %EvalConfig{} = config = Process.get(:eval_llm_config)
    updated_assertions = config.assertions ++ [assertion_fn]
    updated_config = %EvalConfig{config | assertions: updated_assertions}
    Process.put(:eval_llm_config, updated_config)
  end
end
