# 2. Values, functions, and `let`

Functions are values, and application uses whitespace. Try this MiniML line:

```miniml
let add = fun (x : int) -> fun (y : int) -> x + y in let add_two = add 2 in add_two 40
```

The result is `42 : int`. `add 2` returns a function, not a partially
constructed argument list. The new function remembers `x` in a closure.

Follow `EFun` and `EApp` in [the evaluator](../lib/eval.ml). When evaluating a
call, it inserts the argument into the **captured** scope, not the scope at the
call site. See the `fold` definition in [higher_order.mlm](../examples/higher_order.mlm)
for a recursive function returning functions, the corresponding demo in
[the CLI](../bin/main.ml), and the lexical closure and curried-recursion
[tests](../test/test_learn_ocaml.ml).

- **JavaScript:** A closure like `x => y => x + y` has a similar shape; OCaml
  application is written `add 2 40`, not `add(2)(40)`.
- **Java:** A curried lambda can return another functional interface. OCaml
  expresses the shape directly with the right-associative arrow
  `int -> int -> int`.
- **Python:** `lambda x: lambda y: x + y` captures a scope too; OCaml's
  compiler checks the function and argument types.
- **Ruby:** A proc can return a proc and support currying, while OCaml
  expresses each application with the same syntax and checks its type.

**Try it:** Enter `let x = 5 in let add = fun (y : int) -> x + y in let x = 99 in add 3`.
Predict the value before running it; then locate the lookup of `x` in the evaluator.
