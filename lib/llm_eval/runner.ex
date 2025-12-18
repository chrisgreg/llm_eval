defmodule LLMEval.Runner do
  alias LLMEval.Client
  alias LLMEval.EvalConfig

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
