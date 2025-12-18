defmodule LLMEval.DSL do
  defmacro llm_eval(name, do: block) do
    eval_name = String.to_atom("llm_eval_#{String.replace(name, " ", "_")}")

    quote do
      import LLMEval.Helpers

      def unquote(eval_name)(_context) do
        Process.put(:llm_eval_config, LLMEval.EvalConfig.new())
        unquote(block)

        config = Process.get(:llm_eval_config)

        {:ok, results} = LLMEval.Runner.run(config) |> IO.inspect()

        results
      end
    end
  end

  defmacro expect(do: block) do
    quote do
      import LLMEval.Helpers, only: [contains: 1, matches: 1]
      unquote(block)
    end
  end
end
