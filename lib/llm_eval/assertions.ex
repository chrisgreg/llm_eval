defmodule LLMEval.Assertions do
  def contains(asserted_string) do
    fn actual_string ->
      case String.contains?(actual_string, asserted_string) do
        true ->
          {:ok, actual_string}

        false ->
          {:error,
           "Expected string to contain '#{asserted_string}', but it did not. Actual: #{actual_string}"}
      end
    end
  end

  def excludes(excluded_string) do
    fn actual_string ->
      case String.contains?(actual_string, excluded_string) do
        true ->
          {:error,
           "Expected string to exclude '#{excluded_string}', but it did include it. Actual: #{actual_string}"}

        false ->
          {:ok, actual_string}
      end
    end
  end

  def matches(regex) do
    fn actual_string ->
      case Regex.match?(regex, actual_string) do
        true ->
          {:ok, actual_string}

        false ->
          {:error,
           "Expected string to match '#{Regex.source(regex)}', but it did not. Actual: #{actual_string}"}
      end
    end
  end
end
