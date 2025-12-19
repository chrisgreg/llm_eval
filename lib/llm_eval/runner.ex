defmodule LLMEval.Runner do
  @moduledoc """
  Test execution engine that runs LLM tests and collects results.

  This module is responsible for:
  1. Iterating over configured models
  2. Making LLM API calls via `LLMEval.Client`
  3. Running assertions against each response
  4. Collecting and formatting failure messages
  5. Failing the ExUnit test if any assertions fail

  This module is called automatically by the `eval_llm` macro and typically
  not invoked directly.
  """

  alias LLMEval.Client
  alias LLMEval.EvalConfig

  @doc """
  Runs an LLM evaluation test with the given configuration.

  For each model in the config:
  1. Calls the LLM with the prompt
  2. Runs all configured assertions against the response
  3. Collects results

  If any assertions fail, the test fails with a formatted error message
  showing which models failed and which assertions failed for each.

  ## Parameters

  - `config` - An `LLMEval.EvalConfig` struct containing:
    - `models` - List of model identifiers to test
    - `prompt` - The prompt to send
    - `assertions` - List of assertion functions to run

  ## Returns

  - `{:ok, results}` - If all assertions pass
  - Calls `ExUnit.Assertions.flunk/1` if any assertions fail

  ## Result Structure

  Each result in the list contains:
  - `model` - The model identifier
  - `response_text` - The LLM's response
  - `assertion_results` - List of `{:ok, ...}` or `{:error, msg}` tuples

  ## Example

      config = %LLMEval.EvalConfig{
        models: ["openai:gpt-4o-mini"],
        prompt: "What is 2+2?",
        assertions: [contains_fn, excludes_fn]
      }

      {:ok, results} = LLMEval.Runner.run(config)
  """
  def run(%EvalConfig{models: models, prompt: prompt} = config) do
    results =
      for model <- models do
        with {:ok, response_text} <- Client.generate_text(model, prompt) do
          assertion_results =
            for assertion_fn <- config.assertions do
              assertion_fn.(response_text)
            end

          %{model: model, response_text: response_text, assertion_results: assertion_results}
        end
      end

    failures = extract_failures(results)

    if failures != [] do
      message = format_failures(failures)
      ExUnit.Assertions.flunk(message)
    end

    {:ok, results}
  end

  defp extract_failures(results) do
    Enum.filter(results, fn %{assertion_results: results} ->
      Enum.any?(results, fn result ->
        case result do
          {:error, _} -> true
          _ -> false
        end
      end)
    end)
  end

  defp format_failures(failures) do
    Enum.map_join(failures, "\n", fn failure ->
      errors =
        failure.assertion_results
        |> Enum.filter(fn
          {:error, _} -> true
          _ -> false
        end)
        |> Enum.map(fn {:error, msg} -> "  ● #{msg}" end)
        |> Enum.join("\n")

      """
      LLMEval Failures:

      Model: #{failure.model}
      Response: #{failure.response_text}
      Failed Assertions:
      #{errors}
      """
    end)
  end
end
