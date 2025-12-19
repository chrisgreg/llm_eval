defmodule LLMEval.DSL do
  defmacro default_models(model_list) do
    quote do
      @default_llm_models unquote(model_list)
    end
  end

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

  defmacro expect(do: block) do
    quote do
      import LLMEval.Helpers, only: [contains: 1, excludes: 1, matches: 1]
      unquote(block)
    end
  end
end
