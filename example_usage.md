LLM Eval testing library with a DSL - uses ReqLLM under the hood

MVP goals
	1.	One eval spec runs against N models.
	2.	Replayable by default (cassettes), optional record/live.
	3.	Assertions that matter for LLMs without building a whole framework.
	

Out of the box defaults
		•	sensible ReqLLM model defaults
		•	auto cassette recording
		•	auto JSON extraction where possible

Assertions built-in
		•	contains/regex
		•	JSON schema
		•	semantic similarity
		•	metrics (tokens, cost, latency)

# inside test file
use LLMEval

describe "compare model outputs" do
  models ["openai:gpt-5", "openai:gpt-4"]

  eval_llm "geographical accuracy" do
    prompt "what is the capital of France?"
    assert llm_response == "Paris"
  end

  llm_eval "refund policy" do
    prompt do
      system "You are a support agent. Be concise."
      user "Can I get a refund after 45 days?"
    end

    models [
      "openai:gpt-4.1-mini",
      "anthropic:claude-3-5-sonnet"
    ]

    expect do
      contains("refund")
      matches(~r/30\s*days/i)
    end

    compare do
      semantic_agreement(min: 0.82)
      no_outlier(:contains, "refund")
    end
  end
end

# but i also want to ensure JSON is adhered to for example
 Cassette integration

Use Req middleware (via ReqCassette) inside your runner. Users never touch Req.

Cassette key = hash of:
	•	model id
	•	messages
	•	relevant opts (temperature, max_tokens, response_format)
	•	tool config (if/when you add tools)

File path:
test/llm_cassettes/<module>/<test>/<model>/<hash>.json

4) Assertions v0.1 (5 total)

Per-model expect:
	1.	contains/1
	2.	matches/1
	3.	json/0 (parses response as JSON or fails)
	4.	schema/1 (basic JSON schema validation)
	5.	semantic_similar/2 (embedding cosine similarity against expected text)

Cross-model compare:
	•	semantic_agreement(min: x)
Compute embeddings for each output and require pairwise similarity >= x.
	•	no_outlier/2
For MVP, keep it simple: assert every model passes some named predicate (like contains("refund")) or similarity vs median >= threshold.
