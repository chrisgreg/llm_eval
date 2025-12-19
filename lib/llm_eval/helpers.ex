defmodule LLMEval.Helpers do
  alias LLMEval.Assertions
  alias LLMEval.EvalConfig

  def prompt(prompt_text) do
    %EvalConfig{} = config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | prompt: prompt_text}
    Process.put(:eval_llm_config, updated_config)
  end

  def models(models) do
    %EvalConfig{} = config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | models: models}
    Process.put(:eval_llm_config, updated_config)
  end

  def contains(text) do
    checker_fn = Assertions.contains(text)
    update_config(:assertions, checker_fn)
  end

  def excludes(text) do
    checker_fn = Assertions.excludes(text)
    update_config(:assertions, checker_fn)
  end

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
