defmodule LLMEval.Assertions do
  def contains(asserted_string) do
    fn actual_string ->
      case String.contains?(actual_string, asserted_string) do
        true ->
          {:ok, actual_string, asserted_string}

        false ->
          {:error,
           "Expected string to contain '#{asserted_string}', but it did not. Actual: #{actual_string}"}
      end
    end
  end

  def matches(regex) do
    fn actual_string ->
      case Regex.match?(regex, actual_string) do
        true ->
          {:ok, actual_string, regex}

        false ->
          {:error,
           "Expected string to match '#{Regex.source(regex)}', but it did not. Actual: #{actual_string}"}
      end
    end
  end
end
