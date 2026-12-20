# 6. Functors and module types

A module type is a contract for a module. In
[`lib/env.mli`](../lib/env.mli), `KEY` is `Map.OrderedType`: it supplies a
type `t` and a comparison. `S` describes environments with an abstract
`'a t`, plus `empty`, `add`, and `find_opt`.
`Make (K : KEY)` is a **functor**: it takes a module and returns a module.
`with type key = K.t` publishes the relation between the output keys and the
input module without revealing how the map is stored.

[`env.ml`](../lib/env.ml) uses `Map.Make (K)` and instantiates `Make (String)`.
The checker associates names with types and the evaluator associates the
same names with values, using the same `String_env` API. See the recursive
lookup in [factorial.mlm](../examples/factorial.mlm), run the [CLI's](../bin/main.ml)
`repl`, and find the closure capture checks in
[the tests](../test/test_learn_ocaml.ml).

- **JavaScript:** A factory could take a comparator and return map methods;
  the functor takes a module with an associated key type as well.
- **Java:** A `TreeMap<K, V>` with a `Comparator<K>` is analogous operationally;
  a functor can also produce modules that define types.
- **Python:** A factory or a protocol can document the comparator contract.
  OCaml verifies the module argument against `KEY` when applying the functor.
- **Ruby:** A factory can return a class configured for a key type, but its
  method contracts are checked during execution rather than module application.

**Try it:** In a scratch OCaml file, instantiate a second environment with
`module Int_env = Env.Make (Int)` (inside the library namespace).
Predict why `Int_env.add "1" 42 Int_env.empty` is rejected even though
`String_env.add "1" 42 String_env.empty` is valid.
