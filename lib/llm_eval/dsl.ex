defmodule LLMEval.DSL do
  defmacro llm_eval(name, do: block) do
    quote do
      import LLMEval.Helpers

      test unquote(name) do
        Process.put(:llm_eval_config, LLMEval.EvalConfig.new())
        unquote(block)

        config = Process.get(:llm_eval_config)
        LLMEval.Runner.run(config)
      end
    end
  end

  defmacro expect(do: block) do
    quote do
      import LLMEval.Helpers, only: [contains: 1, excludes: 1, matches: 1]
      unquote(block)
    end
  end
end
