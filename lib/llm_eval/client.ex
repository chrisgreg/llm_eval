defmodule LLMEval.Client do
  def generate_text(model, prompt) do
    case ReqLLM.generate_text(model, prompt) do
      {:ok, response} -> parse_text_response(response)
      {:error, reason} -> {:error, reason}
    end
  end

  defp parse_text_response(%{message: %{content: [%{text: text}]}}), do: {:ok, text}
end
