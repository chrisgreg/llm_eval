# Building an LLM Testing DSL in Elixir - Learning Journey

## Overview
Building a testing library for LLMs with a clean DSL, using ReqLLM under the hood. The goal is to let users write tests like:

```elixir
eval_llm "geographical accuracy" do
  prompt "what is the capital of France?"
  models ["openai:gpt-5", "openai:gpt-4"]

  expect do
    contains("Paris")
  end
end
```

## Key Concepts Learned

### 1. Quote and Unquote

**`quote`** = Convert code into AST (Abstract Syntax Tree) - data representation of code
- Code inside `quote` doesn't run immediately
- It returns a data structure representing the code
- Think: "Here's a recipe for code to run later"

**`unquote`** = Inject runtime values into quoted code
- Like template interpolation, but for code
- Takes a value from compile-time and injects it into the generated code
- Think: "Put this current value INTO the time capsule"

Example:
```elixir
name = "Alice"

# Without unquote - 'name' is literal code
quote do
  IO.puts(name)
end
# Generates: IO.puts(name)

# With unquote - inject VALUE of name
quote do
  IO.puts(unquote(name))
end
# Generates: IO.puts("Alice")
```

### 2. Macros Transform Code at Compile Time

Macros don't execute code - they **transform** it. They receive AST and return AST.

```elixir
defmacro eval_llm(name, do: block) do
  # This runs at COMPILE TIME
  # name and block are AST

  quote do
    # This code will be INSERTED into the calling module
    # and run LATER at runtime
  end
end
```

### 3. Process Dictionary for Isolated State

Using `Process.put/2` and `Process.get/1` to store test configuration.

**Why it's safe here:**
- Each test runs in its own process
- Process dictionary is isolated per process
- Perfect for test-scoped state
- ExUnit itself uses this pattern

**Won't cause issues with async tests** because each test has its own process!

## Architecture Decisions

### Two-Phase Design: Config Collection → Execution

**Phase 1 - Collect Configuration (Runtime):**
```elixir
config = %EvalConfig{}
config = prompt(config, "...")
config = models(config, [...])
config = expect(config, [...])
```

**Phase 2 - Execute Test:**
```elixir
LLMEval.Runner.run(config)
# Loop over models, make LLM calls, run assertions
```

### Separate eval_llm vs llm_compare

Decided to have two macros for clarity:
- `eval_llm` = Test one model (or multiple independently)
- `llm_compare` = Explicitly compare multiple models

### Assertion Functions Return Functions (Currying)

Assertions use partial application:

```elixir
def contains(asserted_string) do
  fn actual_string ->
    case String.contains?(actual_string, asserted_string) do
      true -> {:ok, actual_string, asserted_string}
      false -> {:error, "Expected string to contain '#{asserted_string}'..."}
    end
  end
end
```

Pattern:
1. User writes `contains("refund")` → Returns a checker function
2. Later, runner calls `checker_fn.(llm_response)` → Returns `{:ok, ...}` or `{:error, ...}`

## Current File Structure

```
lib/
├── eval_llm.ex              # Main module with __using__
├── dsl.ex                   # eval_llm macro
├── helpers.ex               # prompt/1, models/1, expect/1
├── assertions.ex            # contains/1, matches/1
├── eval_config.ex           # Struct to hold test config
└── runner.ex                # (Next to implement)
```

## Recent Updates

### Default Models Feature
You can now set default models at the module level:

```elixir
defmodule MyTest do
  use ExUnit.Case
  use LLMEval

  default_models ["openai:gpt-4o-mini"]

  eval_llm "test 1" do
    prompt "What is 2+2?"
    # Uses default models
  end

  eval_llm "test 2" do
    prompt "Capital?"
    models ["anthropic:claude-3-5-sonnet"]  # Override
  end
end
```

**Implementation:** Uses module attributes (`@default_llm_models`) set at compile time, with fallback logic in the `eval_llm` macro.

### Formatter Configuration
The `.formatter.exs` is configured to allow cleaner syntax without parentheses:

```elixir
# Instead of:
prompt("text")
contains("value")

# You can write:
prompt "text"
contains "value"
```

This is done via `locals_without_parens` in `.formatter.exs`.

## What We've Built So Far

### 1. LLMEval.EvalConfig (lib/eval_config.ex)
```elixir
defmodule LLMEval.EvalConfig do
  defstruct [:prompt, :models, :assertions]

  def new do
    %LLMEval.EvalConfig{
      prompt: "",
      models: [],
      assertions: []
    }
  end
end
```

### 2. LLMEval.Assertions (lib/assertions.ex)
```elixir
defmodule LLMEval.Assertions do
  def contains(asserted_string) do
    fn actual_string ->
      case String.contains?(actual_string, asserted_string) do
        true ->
          {:ok, actual_string, asserted_string}
        false ->
          {:error, "Expected string to contain '#{asserted_string}', but it did not. Actual: #{actual_string}"}
      end
    end
  end

  def matches(regex) do
    fn actual_string ->
      case Regex.match?(regex, actual_string) do
        true ->
          {:ok, actual_string, Regex.source(regex)}
        false ->
          {:error, "Expected string to match '#{Regex.source(regex)}', but it did not. Actual: #{actual_string}"}
      end
    end
  end
end
```

### 3. LLMEval.Helpers (lib/helpers.ex)
```elixir
defmodule LLMEval.Helpers do
  alias LLMEval.EvalConfig

  def prompt(prompt_text) do
    config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | prompt: prompt_text}
    Process.put(:eval_llm_config, updated_config)
  end

  def models(models_list) do
    config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | models: models_list}
    Process.put(:eval_llm_config, updated_config)
  end

  def expect(assertion_block) do
    config = Process.get(:eval_llm_config)
    updated_config = %EvalConfig{config | assertions: assertion_block}
    Process.put(:eval_llm_config, updated_config)
  end
end
```

### 4. LLMEval.DSL (lib/dsl.ex)
```elixir
defmodule LLMEval.DSL do
  defmacro eval_llm(name, do: block) do
    eval_name = String.to_atom("eval_llm_#{String.replace(name, " ", "_")}")

    quote do
      import LLMEval.Helpers

      def unquote(eval_name)(_context) do
        # Initialize process dictionary with empty config
        Process.put(:eval_llm_config, LLMEval.EvalConfig.new())

        # Execute the user's block - this calls prompt(), models(), expect()
        unquote(block)

        # Get the built-up config
        config = Process.get(:eval_llm_config)

        # TODO: Run the test with LLMEval.Runner.run(config)
        IO.inspect(config, label: "Final config")
      end
    end
  end
end
```

### 5. LLMEval (lib/eval_llm.ex)
```elixir
defmodule LLMEval do
  defmacro __using__(_opts) do
    quote do
      import LLMEval.DSL
    end
  end
end
```

## Current Test Output

```elixir
# lib/test_file.ex
defmodule MyTest do
  use LLMEval

  eval_llm "simple test" do
    prompt("What is the capital of France?")
    models(["openai:gpt-5.2"])
  end
end

# Running in iex
iex> MyTest.eval_llm_simple_test("whoa")
Running test: simple test
Final config: %LLMEval.EvalConfig{
  prompt: "What is the capital of France?",
  models: ["openai:gpt-5.2"],
  assertions: []
}
```

## What's Next

### Immediate Next Steps:

1. **Handle the `expect` block** - Currently `expect` takes a single argument, but users write:
   ```elixir
   expect do
     contains("Paris")
     matches(~r/France/i)
   end
   ```
   Need to make `expect` a macro that collects assertion functions from the block.

2. **Build LLMEval.Runner** - The execution engine:
   ```elixir
   defmodule LLMEval.Runner do
     def run(config) do
       for model <- config.models do
         # Make LLM call
         # Run assertions
         # Handle failures
       end
     end
   end
   ```

3. **Integrate ReqLLM** - Wrapper to make actual LLM calls

4. **Cassette Integration** - For caching/replay

### Open Questions to Resolve:

**When an assertion fails, what should happen?**
- Raise immediately?
- Collect all failures and report at end?
- Use ExUnit's assert to fail the test?

## Key Patterns to Remember

### Pattern 1: Import Inside quote Block
```elixir
quote do
  import SomeModule  # Import in generated code, not in macro
  # Now SomeModule's functions are available
end
```

### Pattern 2: Process Dictionary for Test State
```elixir
# Initialize
Process.put(:key, initial_value)

# Update
value = Process.get(:key)
Process.put(:key, updated_value)

# Read
final_value = Process.get(:key)
```

### Pattern 3: Assertions Return Functions
```elixir
# At compile/setup time
checker = contains("Paris")  # Returns a function

# At runtime
result = checker.(llm_response)  # Execute the check
```

## Common Pitfalls Encountered

1. **Using `import` outside `quote`** - Won't be available in generated code
2. **Forgetting `unquote`** - Variables from macro scope need `unquote` to be injected
3. **Module name inconsistency** - `LlmEval` vs `LLMEval` caused compilation errors
4. **Arity mismatch** - Defining `prompt/2` but calling `prompt/1`
