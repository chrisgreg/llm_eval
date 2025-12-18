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

    {:ok, results}
  end
end
