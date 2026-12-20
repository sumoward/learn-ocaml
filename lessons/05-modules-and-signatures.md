# 5. Modules and signatures

Open [`lib/interpreter.mli`](../lib/interpreter.mli) beside
[`lib/interpreter.ml`](../lib/interpreter.ml). The file module is
`Interpreter`; Dune exposes it under `Learn_ocaml` to
[the CLI](../bin/main.ml). Its signature declares both the full pipeline
(`run_string`, `run_file`) and the separate `parse`, `typecheck`, and
`eval` operations. The helper `read_file` remains private.

That boundary lets the CLI type-check [factorial.mlm](../examples/factorial.mlm)
without evaluating it, and lets the [tests](../test/test_learn_ocaml.ml) assert
which stage rejects particular inputs. An implementation must provide
everything promised by its signature, with compatible types.

- **JavaScript:** Named exports hide module helpers too; an OCaml signature
  also states types and can hide a type's representation.
- **Java:** Interfaces and access modifiers define class contracts. An OCaml
  signature describes a module's values, types, and even submodules.
- **Python:** An underscore and `__all__` communicate what clients should
  import; an OCaml `.mli` actually prevents access to omitted names.
- **Ruby:** Modules often serve as mixins or namespaces. OCaml signatures
  describe a statically checked module boundary, not behavior to mix in.

**Try it:** Compare `dune exec learn_ocaml -- check examples/factorial.mlm`
(`int`) with `dune exec learn_ocaml -- run examples/factorial.mlm`
(`720 : int`). Identify the one operation the `check` route doesn't call.
