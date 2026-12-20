# 9. Writing a type checker and evaluator

[`lib/typecheck.ml`](../lib/typecheck.ml) and
[`lib/eval.ml`](../lib/eval.ml) walk the same AST for different reasons.
The checker validates both branches of an `if` and requires them to agree;
the evaluator executes only the one selected by the condition. The checker
stores **types** in its scope; the evaluator stores **values** and captures
scopes in closures.

Look at `ENil` in each file. The checker creates a fresh unknown element type
and can unify it with a surrounding annotation, as with the recursive
`map` in [higher_order.mlm](../examples/higher_order.mlm). The evaluator just
returns `VNil`. Read the [CLI's demo](../bin/main.ml) that proves evaluation does
not start after a type error, and the matching [tests](../test/test_learn_ocaml.ml)
for contextual empty lists, delayed equality constraints, and runtime failures.

- **JavaScript:** An operation such as `1 + true` coerces its operands;
  MiniML rejects it. OCaml's own compiler checks the checker implementation.
- **Java:** You're used to static checks before execution. Here the checker
  is code you can read, including precisely what makes a call well-typed.
- **Python:** Tools can check Python annotations separately; MiniML checks
  annotations and expression types every time it runs a program.
- **Ruby:** Ruby generally resolves operand behavior when the operator runs.
  MiniML fixes the allowed types for each operator before evaluation.

**Try it:** Compare `:type 1 / 0`, `1 / 0`, `:type []`, and
`:type (fun (xs : int list) -> xs) []` in the REPL. Explain which failures
the checker can detect and which only the evaluator can detect.
