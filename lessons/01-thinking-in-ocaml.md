# 1. Thinking in OCaml

Run `dune exec learn_ocaml -- repl` and enter:

```miniml
let x = 4 in (let x = 9 in x, if x > 2 then x * x else 0)
```

The result is `(9, 16) : int * int`. A binding has a scope; introducing a
second `x` does not replace the first. Both `let` and `if` yield values.

In [`lib/eval.ml`](../lib/eval.ml), find `evaluate`'s `ELet` and `EIf`
cases. `ELet` evaluates the bound expression in the old scope, then evaluates
the body with `Scope.add`; `EIf` evaluates one branch. The
[CLI](../bin/main.ml) prints the resulting value and type, not the library.
Compare the nested `let rec … in` expressions in
[higher_order.mlm](../examples/higher_order.mlm) and the binding and
selected-branch cases in the [tests](../test/test_learn_ocaml.ml).

- **JavaScript:** `const` protects the binding, not what a referenced object
  contains. OCaml makes ordinary bindings immutable but has explicit mutation.
- **Java:** `final` also protects a binding; an OCaml `let … in` is an
  expression with its own result, not a variable declaration statement.
- **Python:** Assigning again can rebind a local name. A new OCaml `let`
  shadows the name only in its body.
- **Ruby:** Ruby's `if` also yields a value; OCaml additionally requires
  the condition to have type `bool` and the branches to agree in type.

**Try it:** Run `if true then 16 else 1 / 0`, then switch the condition
to `false`. Explain why the first succeeds and the second fails.
