# Used by "mix format"
[
  inputs: ["{mix,.formatter}.exs", "{config,lib,test}/**/*.{ex,exs}"],
  locals_without_parens: [
    # LLMEval DSL
    llm_eval: 2,
    expect: 1,
    prompt: 1,
    models: 1,
    contains: 1,
    excludes: 1,
    does_not_contain: 1,
    matches: 1,
    default_models: 1
  ],
  export: [
    locals_without_parens: [
      llm_eval: 2,
      expect: 1,
      prompt: 1,
      models: 1,
      contains: 1,
      excludes: 1,
      does_not_contain: 1,
      matches: 1,
      default_models: 1
    ]
  ]
]
