defmodule LLMEval.Assertions do
  @moduledoc """
  Low-level assertion builders for LLM response validation.

  This module contains functions that return checker functions (closures)
  which validate LLM responses. These are used internally by `LLMEval.Helpers`
  and typically not called directly by users.

  Each function returns a function that takes a response string and returns:
  - `{:ok, response}` if the assertion passes
  - `{:error, message}` if the assertion fails

  This pattern (currying) allows assertions to be configured at test definition
  time but executed later when responses are available.
  """

  @doc """
  Creates a checker function that validates a string contains the expected text.

  ## Parameters

  - `asserted_string` - The text that must be present

  ## Returns

  A function that takes a response string and returns:
  - `{:ok, response}` if the response contains the text
  - `{:error, message}` if it doesn't

  ## Example

      checker = LLMEval.Assertions.contains("Paris")
      checker.("The capital is Paris")  # => {:ok, "The capital is Paris"}
      checker.("The capital is London") # => {:error, "Expected string to contain..."}
  """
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

  @doc """
  Creates a checker function that validates a string does NOT contain the text.

  ## Parameters

  - `excluded_string` - The text that must NOT be present

  ## Returns

  A function that takes a response string and returns:
  - `{:ok, response}` if the response does NOT contain the text
  - `{:error, message}` if it does contain it

  ## Example

      checker = LLMEval.Assertions.excludes("password")
      checker.("Hello there")              # => {:ok, "Hello there"}
      checker.("Your password is 12345")   # => {:error, "Expected string to exclude..."}
  """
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

  @doc """
  Creates a checker function that validates a string matches a regex pattern.

  ## Parameters

  - `regex` - A compiled regex pattern

  ## Returns

  A function that takes a response string and returns:
  - `{:ok, response}` if the response matches the pattern
  - `{:error, message}` if it doesn't match

  ## Example

      checker = LLMEval.Assertions.matches(~r/\d+ days/i)
      checker.("You have 30 days")   # => {:ok, "You have 30 days"}
      checker.("No time limit")      # => {:error, "Expected string to match..."}
  """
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
