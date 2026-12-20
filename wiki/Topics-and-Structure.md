# Topics and Structure

Trace `dune exec learn_ocaml -- run examples/lists.mlm`:

| Stage | OCaml module | What to look for |
| --- | --- | --- |
| Read | [`Interpreter`](https://github.com/sumoward/learn-ocaml/blob/master/lib/interpreter.ml) | File I/O at the pipeline boundary; `let*` forwards the first error. |
| Lex | [`Lexer`](https://github.com/sumoward/learn-ocaml/blob/master/lib/lexer.ml) | Variants for tokens, a record for byte offsets, and a depth counter for nested comments. |
| Parse | [`Parser`](https://github.com/sumoward/learn-ocaml/blob/master/lib/parser.ml) | Precedence and associativity, list literals rewritten as cons nodes, and separate pattern syntax. |
| Check | [`Typecheck`](https://github.com/sumoward/learn-ocaml/blob/master/lib/typecheck.ml) | An exhaustive walk over syntax, unification for empty list elements, and lexical scopes mapping names to types. |
| Evaluate | [`Eval`](https://github.com/sumoward/learn-ocaml/blob/master/lib/eval.ml) | Captured scopes mapping names to values; branches, call-by-value application, and pattern matching. |
| Render | [`Pretty`](https://github.com/sumoward/learn-ocaml/blob/master/lib/pretty.ml) and [`main.ml`](https://github.com/sumoward/learn-ocaml/blob/master/bin/main.ml) | Present the result, type, or diagnostic and choose the command's exit code. |

`Ast` defines the shared variants. The `Env.Make` functor wraps a persistent
map with an abstract interface reused by the checker and evaluator.
Signatures in `.mli` files expose only what callers need. Follow the
[ten lessons](https://github.com/sumoward/learn-ocaml#lessons) for exercises,
or look at the [test runner](https://github.com/sumoward/learn-ocaml/blob/master/test/test_learn_ocaml.ml)
to see the stages used independently.
