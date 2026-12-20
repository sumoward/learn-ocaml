# Learning Notes

Start with the [ten numbered lessons](https://github.com/sumoward/learn-ocaml#lessons).
A few useful bridges from languages you may know:

- **JavaScript:** A JavaScript closure also keeps its lexical environment.
  Try shadowing a captured name at the call site and predicting the result.
- **Java:** Think sealed types and pattern switches, but with type
  inference and variants whose alternatives fit in one declaration.
- **Python:** A structural match can look familiar. OCaml also checks many
  matches for exhaustiveness because the variant cases are declared.
- **Ruby:** `if` is an expression in both languages. In OCaml the condition
  has type `bool` and the two results have to agree in type.

Try these in order in the MiniML REPL:

| Input | What to look for |
| --- | --- |
| `:ast [1; 2]` | Lists are written with brackets but represented by cons cells. |
| `let x = 2 in let f = fun (y : int) -> x + y in let x = 100 in f 3` | The closure returns `5`, not `103`. |
| `:type (fun (xs : int list) -> xs) []` | A function's parameter supplies the empty list's element type. |
| `:type 1 / 0` and then `1 / 0` | Type checking succeeds; evaluating fails. |
| `match 2 with 1 -> true` | A well-typed match may still fail at runtime. |

MiniML is smaller than OCaml: explicit parameter annotations, monomorphic
bindings, pair rather than arbitrary tuple syntax, and no static exhaustiveness
check for MiniML matches. OCaml, the host language, checks its own pattern matches.
