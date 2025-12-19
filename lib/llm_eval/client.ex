defmodule LLMEval.Client do
  @moduledoc """
  Client wrapper for ReqLLM that handles LLM API calls.

  This module provides a simplified interface to ReqLLM, handling the details
  of making API calls and extracting text responses. It currently supports
  text generation and will support structured output in the future.
  """

  @doc """
  Generates text from an LLM using the specified model and prompt.

  This function wraps ReqLLM's `generate_text/2` and extracts just the text
  content from the response, making it easier to work with in tests.

  ## Parameters

  - `model` - Model identifier in format `"provider:model"` (e.g., `"openai:gpt-4o-mini"`)
  - `prompt` - The prompt string to send to the model

  ## Returns

  - `{:ok, text}` - The text response from the LLM
  - `{:error, reason}` - If the API call fails

  ## Example

      {:ok, response} = LLMEval.Client.generate_text("openai:gpt-4o-mini", "What is 2+2?")
      # => {:ok, "2 + 2 equals 4."}

  ## API Keys

  Requires appropriate API keys to be configured via environment variables
  or config files. See ReqLLM documentation for details.
  """
  def generate_text(model, prompt) do
    case ReqLLM.generate_text(model, prompt) do
      {:ok, response} -> parse_text_response(response)
      {:error, reason} -> {:error, reason}
    end
  end

  defp parse_text_response(%{message: %{content: [%{text: text}]}}), do: {:ok, text}
end
