defmodule LlmEvalTest do
  use ExUnit.Case
  doctest LlmEval

  test "greets the world" do
    assert LlmEval.hello() == :world
  end
end
