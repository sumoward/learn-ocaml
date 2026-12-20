# 10. Tooling, Dune, and architecture

[`dune-project`](../dune-project) selects Dune language 2.9.
[`lib/dune`](../lib/dune) builds the library; [`bin/dune`](../bin/dune)
makes `learn_ocaml` runnable; [`test/dune`](../test/dune) registers the
[dependency-free test runner](../test/test_learn_ocaml.ml) and example files.
No external libraries are needed.

Follow [factorial.mlm](../examples/factorial.mlm) from `run` in
[`bin/main.ml`](../bin/main.ml) through `Interpreter.run_file` in
[`lib/interpreter.ml`](../lib/interpreter.ml). The CLI handles arguments,
output, and exit status; the interpreter reads the file and runs the stages.
Tests can call those stages directly, while CI additionally checks that
the executable behaves correctly on the demo and examples.

- **JavaScript:** Think of Dune targets as providing some of what npm scripts
  do, plus a dependency-tracked build of libraries and executables.
- **Java:** Like a small Maven or Gradle build, Dune distinguishes library,
  application, and test targets without hand-writing compile order.
- **Python:** Instead of starting a source module directly, `dune exec`
  builds the OCaml target when needed and then runs it.
- **Ruby:** A Rake task can run commands, while Dune understands OCaml
  compilation units and tracks which modules depend on each other.

**Try it:** Run these from the repository root. Find the corresponding
commands in [CI](../.github/workflows/ci.yml) and the factorial assertion in
the test runner.

```sh
dune build
dune runtest
dune exec learn_ocaml -- run examples/factorial.mlm
```
