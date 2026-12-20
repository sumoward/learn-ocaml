# 3. Variants and pattern matching

Look at [`Ast.expr` and `Ast.pattern`](../lib/ast.mli). An `EIf` carries
three expressions, an `EInt` carries one integer, and `ENil` carries
nothing. The constructor records which payload a caller can expect. This
is a *sum type*: one of a fixed set of alternatives.

OCaml checks matches over that set. In [the evaluator](../lib/eval.ml),
`evaluate` dispatches over all `expr` constructors; `matches` also compares
MiniML patterns to runtime values. These are different layers: the host
compiler checks the OCaml matches, but MiniML deliberately reports an
uncovered pattern at runtime. Follow the `head :: _` case in
[lists.mlm](../examples/lists.mlm), the tuple/list demo in
[the CLI](../bin/main.ml), and the non-exhaustive match
[test](../test/test_learn_ocaml.ml).

- **JavaScript:** To represent these nodes with plain objects you might use a
  `tag` and switch on it. JavaScript itself doesn't check that you handled
  every tag or that a payload matches it.
- **Java:** A sealed interface with record implementations and a pattern
  switch is a close model; an OCaml variant puts the alternatives in one
  declaration.
- **Python:** Structural `match` can destructure class instances, but the
  Python runtime doesn't check all alternatives up front.
- **Ruby:** `case … in` can destructure arrays and objects; OCaml's compiler
  can warn on an omitted constructor of a closed variant.

**Try it:** Run this, then add a wildcard arm `| _ -> "other"`:

```miniml
match (true, [2; 3]) with | (false, h :: _) -> "first" | (_, []) -> "empty"
```

The first version reports a runtime error, not a MiniML type error.
