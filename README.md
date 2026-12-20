# Learn OCaml

MiniML is a tiny expression language with integers, booleans, strings, unit,
pairs, lists, functions, and pattern matching. The interpreter is written in
OCaml; MiniML is the language it runs. This is day 6 of the Language-a-Day
series.

An interpreter gives OCaml's features a job to do. **Variants** describe the
finite kinds of tokens, syntax, types, values, and errors. **Pattern matching**
lets the OCaml compiler check that key passes handle every constructor.
**`.mli` signatures** define what each module exposes. A **functor** builds the
lexical environment from ordered keys. And there are two type checkers in play:
OCaml's compiler checks our implementation; MiniML's type checker rejects bad
programs before the evaluator runs.

## Coming from another language

| If you know… | A useful bridge to OCaml | What changes here |
| --- | --- | --- |
| JavaScript | Closures and object destructuring | Ordinary bindings are immutable like `const`; closed variants and `option` give the compiler more information than object tags or `undefined`. |
| Java | Sealed types, record patterns, and interfaces | Variant constructors and pattern matches are compact; types are inferred in many places, and signatures describe modules rather than just objects. |
| Python | Structural `match`, tuples, and dictionary lookups | An OCaml variant is a declared set of cases the compiler can check; a missing map key is an explicit `None`. |
| Ruby | Blocks, pattern matching, and expression-valued `if` | OCaml checks argument and result types before running; persistent lists and maps make scope changes explicit. |

## Setup

Use **OCaml 4.13+** and **Dune 2.9+**. MiniML requires no third-party OCaml
libraries. Pick one installation method:

```sh
# Ubuntu / Debian
sudo apt-get update
sudo apt-get install -y ocaml ocaml-dune

# macOS with Homebrew
brew install ocaml dune

# With opam already installed (new opam setup)
opam init
opam switch create 4.14.2
eval "$(opam env)"
opam install dune
```

Verify the tools and enter the checkout:

```sh
ocamlc -version
dune --version
git clone https://github.com/sumoward/learn-ocaml.git
cd learn-ocaml
```

## Build, test, and run

```sh
dune build
dune runtest
dune exec learn_ocaml -- demo
dune exec learn_ocaml -- run examples/factorial.mlm
dune exec learn_ocaml -- run examples/lists.mlm
dune exec learn_ocaml -- run examples/higher_order.mlm
dune exec learn_ocaml -- check examples/higher_order.mlm
dune exec learn_ocaml -- repl
```

Running without arguments also starts the demo. `run` prints a value and its
type; `check` prints the type without evaluating the expression. In the REPL,
enter one expression per line. Try `:type 1 / 0` (which prints `int`),
`:ast [1; 2]` (which shows cons cells), `:help`, and `:quit`. REPL lines
do not share bindings.

MiniML borrows OCaml syntax, not the full language: function parameters have
annotations, recursive definitions also declare a return type, and `let`
bindings are monomorphic. An empty list needs context if its element type
would otherwise be unknown in the final result. For example,
`(fun (xs : int list) -> xs) []` works. A well-typed program can still fail at
runtime, for example on division by zero or a match with no applicable arm.

## Project structure

| Path | Role |
| --- | --- |
| [`lib/`](lib/) | `Lexer` → `Parser` → `Typecheck` → `Eval`, wired together by `Interpreter`; `Ast`, `Env`, `Error`, and `Pretty` support those stages. |
| [`bin/main.ml`](bin/main.ml) | Demo, file commands, REPL, and output formatting. |
| [`examples/`](examples/) | Factorial, list destructuring, and higher-order functions written in MiniML. |
| [`test/test_learn_ocaml.ml`](test/test_learn_ocaml.ml) | Named checks for each stage and all three example programs. |
| [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | Ubuntu build, tests, demo, and example runs. |

## Lessons

1. [Thinking in OCaml](lessons/01-thinking-in-ocaml.md)
2. [Values, functions, and `let`](lessons/02-values-functions-and-let.md)
3. [Variants and pattern matching](lessons/03-variants-and-pattern-matching.md)
4. [Records, tuples, and lists](lessons/04-records-tuples-and-lists.md)
5. [Modules and signatures](lessons/05-modules-and-signatures.md)
6. [Functors and module types](lessons/06-functors-and-module-types.md)
7. [Errors as values](lessons/07-errors-as-values.md)
8. [Building a lexer and parser](lessons/08-building-a-lexer-and-parser.md)
9. [Writing a type checker and evaluator](lessons/09-writing-a-type-checker-and-evaluator.md)
10. [Tooling, Dune, and architecture](lessons/10-tooling-dune-and-architecture.md)

## Documentation

- [GitHub Wiki](https://github.com/sumoward/learn-ocaml/wiki)
- [AI lessons learned on GitHub Wiki](https://github.com/sumoward/learn-ocaml/wiki/AI-Lessons-Learned)

The wiki source pages are kept in [`wiki/`](wiki/): [Home](wiki/Home.md),
[Setup and Build](wiki/Setup-and-Build.md),
[Topics and Structure](wiki/Topics-and-Structure.md),
[Learning Notes](wiki/Learning-Notes.md),
[AI Lessons Learned](wiki/AI-Lessons-Learned.md), and
[Sidebar](wiki/_Sidebar.md). Read these copies if the live wiki has not yet
been published.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [ACCESSIBILITY.md](ACCESSIBILITY.md).
Participation is covered by [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
For security issues, see [SECURITY.md](SECURITY.md).

## Licence

MIT — see [LICENSE](LICENSE).
