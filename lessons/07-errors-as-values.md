# 7. Errors as values

[`lib/error.mli`](../lib/error.mli) distinguishes lexing, parsing, type
checking, and runtime failures. The public pipeline returns
`('a, Error.t) result`: either `Ok value` or `Error problem`.
Read [`run_string`](../lib/interpreter.ml): `let* expression = parse source`
uses `Result.bind`. It runs the rest only on `Ok`; the first `Error` is
returned unchanged. Some stages use private exceptions to leave deeply nested
routines, but catch them at their public boundary.

When you `run` [factorial.mlm](../examples/factorial.mlm) the
[CLI's `report`](../bin/main.ml) displays success. A failed `run` prints the
structured error to stderr and returns exit status 1. The
[tests](../test/test_learn_ocaml.ml) check error constructors rather than
depending on exact diagnostic text.

- **JavaScript:** `throw` and rejected promises can carry errors, but
  `Result` makes branch handling explicit at the call site.
- **Java:** Checked exceptions declare some failure paths; an OCaml
  `result` is an ordinary value you can match, store, or compose.
- **Python:** A Python function may raise even if its return annotation
  looks like success. Here the public return type includes the failure.
- **Ruby:** Ruby code can choose exceptions or explicit result objects.
  OCaml directly expresses and checks the two cases as a variant.

**Try it:** Run three lines in the REPL and name the stage that rejects
each:

```miniml
1 + @
1 +
let doomed = 1 / 0 in doomed + true
```

The last line is rejected during type checking; the evaluator never divides.
